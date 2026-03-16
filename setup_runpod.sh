#!/bin/bash

################################################################################
# RunPod GPU Setup Script
# Sets up: Isaac Sim 4.2.0 + Isaac Lab + Gazebo Harmonic + ROS 2 Jazzy
# Target: Ubuntu 24.04 (Noble) with NVIDIA GPU
# Template: UV 0.7.2 - Cuda 12.6 - Ubuntu 24.04
# Author: WitSense AI
# Date: March 2026
################################################################################

set -e  # Exit on error

# Color output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

################################################################################
# Configuration
################################################################################

ISAAC_SIM_VERSION="4.5.0"
ISAAC_SIM_URL="https://install.launcher.omniverse.nvidia.com/installers/omniverse-launcher-linux.AppImage"
ROS_DISTRO="jazzy"
UBUNTU_VERSION="noble"  # Ubuntu 24.04
WORKSPACE_DIR="$HOME/ros2_ws"
ISAAC_LAB_DIR="$HOME/Isaac/IsaacLab"

################################################################################
# System Check
################################################################################

log_info "Starting RunPod GPU Instance Setup..."

# Check if running as root
if [ "$EUID" -eq 0 ]; then 
    log_warn "Running as root. This is typical for RunPod containers."
fi

# Check GPU
log_info "Checking for NVIDIA GPU..."
if ! command -v nvidia-smi &> /dev/null; then
    log_error "nvidia-smi not found. NVIDIA drivers may not be installed."
    exit 1
fi

nvidia-smi
GPU_MEMORY=$(nvidia-smi --query-gpu=memory.total --format=csv,noheader,nounits | head -n 1)
log_info "Detected GPU with ${GPU_MEMORY}MB VRAM"

if [ "$GPU_MEMORY" -lt 20000 ]; then
    log_warn "GPU has less than 20GB VRAM. Isaac Sim may have performance issues."
fi

# Check disk space
AVAILABLE_SPACE=$(df -BG / | awk 'NR==2 {print $4}' | sed 's/G//')
log_info "Available disk space: ${AVAILABLE_SPACE}GB"

if [ "$AVAILABLE_SPACE" -lt 50 ]; then
    log_error "Insufficient disk space. Need at least 50GB, have ${AVAILABLE_SPACE}GB"
    exit 1
fi

################################################################################
# System Updates and Dependencies
################################################################################

log_info "Updating system packages..."
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get upgrade -y

log_info "Installing core dependencies..."
apt-get install -y \
    build-essential \
    cmake \
    git \
    wget \
    curl \
    vim \
    nano \
    htop \
    tmux \
    python3-pip \
    python3-dev \
    python3-venv \
    libssl-dev \
    libffi-dev \
    libxml2-dev \
    libxslt1-dev \
    zlib1g-dev \
    libjpeg-dev \
    libpng-dev \
    libgl1 \
    libglib2.0-0t64 \
    libsm6 \
    libxext6 \
    libxrender-dev \
    libgomp1 \
    gnupg \
    lsb-release \
    software-properties-common \
    ca-certificates

################################################################################
# Install Isaac Sim
################################################################################

################################################################################
# Install Isaac Sim
################################################################################

log_info "Preparing for Isaac Sim installation..."

# Create installation directory structure
ISAAC_SIM_DIR="$HOME/.local/share/ov/pkg/isaac-sim-${ISAAC_SIM_VERSION}"
mkdir -p "$(dirname $ISAAC_SIM_DIR)"

# Isaac Sim is best installed via Docker or manual download
log_warn "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
log_warn "Isaac Sim Installation (Version ${ISAAC_SIM_VERSION})"
log_warn "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
log_warn ""
log_warn "Isaac Sim requires manual installation. Choose one method:"
log_warn ""
log_warn "Method 1 (Recommended): Docker Container"
log_warn "  # Latest stable release"
log_warn "  docker pull nvcr.io/nvidia/isaac-sim:4.5.0"
log_warn ""
log_warn "  # Or use 'latest' tag for cutting edge"
log_warn "  docker pull nvcr.io/nvidia/isaac-sim:latest"
log_warn ""
log_warn "  # Run Isaac Sim container"
log_warn "  docker run --gpus all -it --rm \\"
log_warn "    -v ~/workspace:/workspace \\"
log_warn "    nvcr.io/nvidia/isaac-sim:4.5.0"
log_warn ""
log_warn "Method 2: Direct Download (AppImage)"
log_warn "  wget https://install.launcher.omniverse.nvidia.com/installers/omniverse-launcher-linux.AppImage"
log_warn "  chmod +x omniverse-launcher-linux.AppImage"
log_warn "  ./omniverse-launcher-linux.AppImage"
log_warn "  # Then install Isaac Sim 4.5.0 from the launcher"
log_warn ""
log_warn "Method 3: Python pip (Experimental - may require NGC credentials)"
log_warn "  pip install --break-system-packages isaacsim \\"
log_warn "    --extra-index-url https://pypi.nvidia.com"
log_warn ""
log_warn "Latest versions available:"
log_warn "  - Isaac Sim 4.5.0 (Latest Stable - February 2025)"
log_warn "  - Isaac Sim 4.2.0 (LTS - More stable)"
log_warn "  - Isaac Sim 2023.1.1 (Legacy)"
log_warn ""
log_warn "Note: Isaac Lab supports multiple Isaac Sim versions"
log_warn "      Gazebo/PyBullet also work without Isaac Sim"
log_warn ""
log_warn "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# Set up Isaac Sim environment (for when it's installed)
cat > ~/.isaac_env << EOF
# Isaac Sim Environment (Version ${ISAAC_SIM_VERSION})
export ISAAC_SIM_PATH=~/.local/share/ov/pkg/isaac-sim-${ISAAC_SIM_VERSION}
export PYTHONPATH=\$ISAAC_SIM_PATH/exts/omni.isaac.kit/pip_prebundle:\$PYTHONPATH
export CARB_APP_PATH=\$ISAAC_SIM_PATH/kit
export LD_LIBRARY_PATH=\$ISAAC_SIM_PATH/exts/omni.isaac.core/pip_prebundle:\$LD_LIBRARY_PATH

# Aliases for different installation methods
alias isaac_sim_docker='docker run --gpus all -it --rm -v ~/workspace:/workspace nvcr.io/nvidia/isaac-sim:${ISAAC_SIM_VERSION}'
alias isaac_sim_python='~/.local/share/ov/pkg/isaac-sim-${ISAAC_SIM_VERSION}/python.sh'
EOF

log_info "Isaac Sim directory structure created at: $(dirname $ISAAC_SIM_DIR)"
log_info "Isaac Sim environment file created at: ~/.isaac_env"
log_info "Install Isaac Sim manually after this script completes."

################################################################################
# Install Isaac Lab
################################################################################

log_info "Installing Isaac Lab..."

# Clone Isaac Lab repository
if [ ! -d "$ISAAC_LAB_DIR" ]; then
    mkdir -p "$(dirname $ISAAC_LAB_DIR)"
    git clone https://github.com/isaac-sim/IsaacLab.git "$ISAAC_LAB_DIR"
fi

cd "$ISAAC_LAB_DIR"

# Create Isaac Lab environment
log_info "Setting up Isaac Lab environment..."
./isaaclab.sh --install

# Install RL dependencies
log_info "Installing RL frameworks..."
pip3 install stable-baselines3[extra] --break-system-packages
pip3 install rl-games --break-system-packages
pip3 install rsl-rl --break-system-packages

# Install additional utilities
pip3 install tensorboard wandb --break-system-packages

log_info "Isaac Lab installation complete."

################################################################################
# Install ROS 2 Kilted
################################################################################

log_info "Installing ROS 2 ${ROS_DISTRO}..."

# Add ROS 2 repository
log_info "Adding ROS 2 apt repository..."
curl -sSL https://raw.githubusercontent.com/ros/rosdistro/master/ros.key -o /usr/share/keyrings/ros-archive-keyring.gpg

echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/ros-archive-keyring.gpg] http://packages.ros.org/ros2/ubuntu ${UBUNTU_VERSION} main" | tee /etc/apt/sources.list.d/ros2.list > /dev/null

apt-get update

# Install ROS 2 Desktop (includes RViz, demos, tutorials)
log_info "Installing ROS 2 Desktop..."
apt-get install -y ros-${ROS_DISTRO}-desktop

# Install development tools
log_info "Installing ROS 2 development tools..."
apt-get install -y \
    ros-${ROS_DISTRO}-ros-base \
    ros-dev-tools \
    python3-colcon-common-extensions \
    python3-rosdep \
    python3-vcstool

# Initialize rosdep
if [ ! -f /etc/ros/rosdep/sources.list.d/20-default.list ]; then
    log_info "Initializing rosdep..."
    rosdep init
fi
rosdep update

# Create ROS 2 workspace
log_info "Creating ROS 2 workspace at ${WORKSPACE_DIR}..."
mkdir -p ${WORKSPACE_DIR}/src
cd ${WORKSPACE_DIR}
source /opt/ros/${ROS_DISTRO}/setup.bash
colcon build

log_info "ROS 2 installation complete."

################################################################################
# Install Gazebo Harmonic
################################################################################

log_info "Installing Gazebo Harmonic..."

# Add Gazebo repository
log_info "Adding Gazebo apt repository..."
wget https://packages.osrfoundation.org/gazebo.gpg -O /usr/share/keyrings/pkgs-osrf-archive-keyring.gpg

echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/pkgs-osrf-archive-keyring.gpg] http://packages.osrfoundation.org/gazebo/ubuntu-stable ${UBUNTU_VERSION} main" | tee /etc/apt/sources.list.d/gazebo-stable.list > /dev/null

apt-get update

# Install Gazebo Harmonic
log_info "Installing Gazebo Harmonic..."
apt-get install -y gz-harmonic

# Install ROS-Gazebo bridge
log_info "Installing ROS 2 - Gazebo bridge..."
apt-get install -y ros-${ROS_DISTRO}-ros-gz

log_info "Gazebo installation complete."

################################################################################
# Environment Configuration
################################################################################

log_info "Configuring environment..."

# Add to bashrc
cat >> ~/.bashrc << 'EOF'

# ============================================================================
# RunPod Robotics Environment (Ubuntu 24.04 + ROS 2 Jazzy)
# ============================================================================

# ROS 2 Jazzy
source /opt/ros/jazzy/setup.bash

# ROS 2 Workspace
if [ -f ~/ros2_ws/install/setup.bash ]; then
    source ~/ros2_ws/install/setup.bash
fi

# Isaac Sim
export ISAAC_SIM_PATH=~/.local/share/ov/pkg/isaac-sim-4.2.0
export PYTHONPATH=$ISAAC_SIM_PATH/exts/omni.isaac.kit/pip_prebundle:$PYTHONPATH
export CARB_APP_PATH=$ISAAC_SIM_PATH/kit
export LD_LIBRARY_PATH=$ISAAC_SIM_PATH/exts/omni.isaac.core/pip_prebundle:$LD_LIBRARY_PATH

# Isaac Lab
export ISAAC_LAB_PATH=~/Isaac/IsaacLab

# Gazebo
export GZ_VERSION=harmonic

# DDS Configuration (use Cyclone DDS for better performance)
export RMW_IMPLEMENTATION=rmw_cyclonedds_cpp

# Helpful aliases
alias ros2_build='cd ~/ros2_ws && colcon build --symlink-install'
alias ros2_clean='cd ~/ros2_ws && rm -rf build install log'
alias isaac_lab='source ~/Isaac/IsaacLab/isaaclab.sh'

EOF

log_info "Environment configuration complete."

################################################################################
# Install Additional Utilities
################################################################################

log_info "Installing additional utilities..."

# Install Cyclone DDS (better than FastDDS for some use cases)
apt-get install -y ros-${ROS_DISTRO}-rmw-cyclonedds-cpp

# Install common ROS 2 packages
apt-get install -y \
    ros-${ROS_DISTRO}-navigation2 \
    ros-${ROS_DISTRO}-nav2-bringup \
    ros-${ROS_DISTRO}-slam-toolbox \
    ros-${ROS_DISTRO}-robot-localization \
    ros-${ROS_DISTRO}-moveit \
    ros-${ROS_DISTRO}-gazebo-ros-pkgs \
    ros-${ROS_DISTRO}-controller-manager \
    ros-${ROS_DISTRO}-joint-state-publisher \
    ros-${ROS_DISTRO}-robot-state-publisher \
    ros-${ROS_DISTRO}-xacro

# Install visualization tools
apt-get install -y \
    ros-${ROS_DISTRO}-rqt \
    ros-${ROS_DISTRO}-rqt-common-plugins \
    ros-${ROS_DISTRO}-plotjuggler-ros

# Python packages for robotics
pip3 install --break-system-packages \
    numpy \
    scipy \
    matplotlib \
    opencv-python \
    transformers \
    gymnasium \
    pybullet

# Install PyTorch with CUDA 12.1 support
pip3 install --break-system-packages \
    torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu121

################################################################################
# Create Helper Scripts
################################################################################

log_info "Creating helper scripts..."

# Isaac Lab training script
cat > ~/run_isaac_lab_training.sh << 'EOF'
#!/bin/bash
# Quick script to launch Isaac Lab RL training

source ~/Isaac/IsaacLab/isaaclab.sh
cd ~/Isaac/IsaacLab

# Default task: Cartpole
TASK=${1:-Isaac-Cartpole-v0}
NUM_ENVS=${2:-4096}

echo "Training task: $TASK with $NUM_ENVS environments"

./isaaclab.sh -p source/standalone/workflows/rl_games/train.py \
    --task $TASK \
    --num_envs $NUM_ENVS \
    --headless
EOF
chmod +x ~/run_isaac_lab_training.sh

# ROS 2 + Gazebo launcher
cat > ~/launch_gazebo_ros.sh << 'EOF'
#!/bin/bash
# Launch Gazebo with ROS 2 bridge

source /opt/ros/jazzy/setup.bash
source ~/ros2_ws/install/setup.bash

WORLD_FILE=${1:-shapes.sdf}

echo "Launching Gazebo with world: $WORLD_FILE"

ros2 launch ros_gz_sim gz_sim.launch.py gz_args:="$WORLD_FILE"
EOF
chmod +x ~/launch_gazebo_ros.sh

# System status checker
cat > ~/check_setup.sh << 'EOF'
#!/bin/bash
# Verify installation status

echo "=== System Check ==="
echo "GPU Status:"
nvidia-smi --query-gpu=name,memory.total --format=csv

echo ""
echo "=== Isaac Sim ==="
if [ -d ~/.local/share/ov/pkg/isaac-sim-4.5.0 ]; then
    echo "✓ Isaac Sim 4.5.0 installed"
    ls -lh ~/.local/share/ov/pkg/isaac-sim-4.5.0/python.sh 2>/dev/null || echo "  (Docker installation detected)"
elif [ -d ~/.local/share/ov/pkg/isaac-sim-4.2.0 ]; then
    echo "✓ Isaac Sim 4.2.0 installed"
    ls -lh ~/.local/share/ov/pkg/isaac-sim-4.2.0/python.sh 2>/dev/null || echo "  (Docker installation detected)"
else
    echo "✗ Isaac Sim NOT found (install manually)"
    echo "  Quick install: docker pull nvcr.io/nvidia/isaac-sim:4.5.0"
fi

# Check for Docker Isaac Sim
if docker images | grep -q "isaac-sim"; then
    echo "✓ Isaac Sim Docker image found:"
    docker images | grep isaac-sim
fi

echo ""
echo "=== Isaac Lab ==="
if [ -d ~/Isaac/IsaacLab ]; then
    echo "✓ Isaac Lab installed"
    cd ~/Isaac/IsaacLab && git log -1 --oneline
else
    echo "✗ Isaac Lab NOT found"
fi

echo ""
echo "=== ROS 2 Jazzy ==="
source /opt/ros/jazzy/setup.bash 2>/dev/null
ros2 --version
ros2 pkg list | head -10

echo ""
echo "=== Gazebo ==="
gz sim --version

echo ""
echo "=== Python Packages ==="
pip3 list | grep -E "(torch|stable-baselines3|rl-games|gymnasium)"

echo ""
echo "=== Disk Usage ==="
df -h / | grep -E '(Filesystem|/$)'

EOF
chmod +x ~/check_setup.sh

################################################################################
# Cleanup
################################################################################

log_info "Cleaning up..."
apt-get autoremove -y
apt-get clean
rm -rf /var/lib/apt/lists/*

################################################################################
# Final Summary
################################################################################

log_info "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
log_info "Setup Complete! 🚀"
log_info "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
log_info ""
log_info "Installed Components:"
log_info "  ✓ Isaac Lab (with RL frameworks)"
log_info "  ✓ ROS 2 Jazzy (Ubuntu 24.04)"
log_info "  ✓ Gazebo Harmonic"
log_info "  ✓ ROS-Gazebo Bridge"
log_info "  ✓ PyTorch with CUDA 12.1"
log_info ""
log_info "Components Requiring Manual Installation:"
log_info "  ⚠ Isaac Sim ${ISAAC_SIM_VERSION} - See instructions above"
log_info "    Quick install: docker pull nvcr.io/nvidia/isaac-sim:4.2.0"
log_info ""
log_info "Helper Scripts:"
log_info "  ~/run_isaac_lab_training.sh - Quick Isaac Lab training"
log_info "  ~/launch_gazebo_ros.sh - Launch Gazebo with ROS 2"
log_info "  ~/check_setup.sh - Verify installation"
log_info ""
log_info "Next Steps:"
log_info "  1. Source environment: source ~/.bashrc"
log_info "  2. Check setup: ~/check_setup.sh"
log_info "  3. (Optional) Install Isaac Sim using Docker or manual download"
log_info "  4. Test Isaac Lab: ~/run_isaac_lab_training.sh"
log_info "  5. Test Gazebo: ~/launch_gazebo_ros.sh"
log_info ""
log_info "For detailed instructions, see SETUP_STEPS.md"
log_info "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# Source the new bashrc
source ~/.bashrc

exit 0
