# RunPod GPU Setup Guide: Isaac Sim + Isaac Lab + Gazebo + ROS 2

## Overview
This guide walks you through setting up a RunPod GPU instance with:
- **Isaac Sim** (NVIDIA Omniverse robotics simulator)
- **Isaac Lab** (RL framework for Isaac Sim)
- **Gazebo** (Gazebo Harmonic - latest version)
- **ROS 2** (Kilted or Jazzy)

## Prerequisites
- RunPod account with GPU credits
- SSH access enabled on your RunPod instance
- Basic familiarity with Docker and Linux

## Step 1: Provision RunPod Instance

### Recommended Specifications
- **GPU**: RTX 4090, A5000, A6000, or higher (minimum 24GB VRAM)
  - A5000 recommended for cost/performance balance
  - RTX 4090 for maximum performance at lower cost than A6000
- **RAM**: 32GB+ system RAM
- **Storage**: See breakdown below
- **Template**: `UV 0.7.2 - Cuda 12.6 - Ubuntu 24.04`

### Storage Requirements Breakdown

**Minimum Configuration (Training only, no GUI):**
- Base template: ~15GB
- Isaac Sim 4.2.0: ~30GB
- Isaac Lab + dependencies: ~8GB
- ROS 2 Jazzy: ~3GB
- Gazebo Harmonic: ~2GB
- System overhead & logs: ~5GB
- **Total minimum: 65GB**
- **Recommended: 80GB** (includes buffer for training logs/checkpoints)

**Comfortable Configuration (With GUI, multiple experiments):**
- All above: ~63GB
- Training logs & checkpoints: ~15-20GB (multiple runs)
- VNC/GUI components: ~2GB
- Additional Python packages: ~3GB
- Datasets (if needed): variable
- **Recommended: 100-120GB**

**Cost Optimization Strategy:**
1. **Start with 80GB** for pure training workflows
2. Store model checkpoints on RunPod Network Volume (separate, persistent)
3. Clean up old logs regularly: `~/Isaac/IsaacLab/logs/`
4. Use headless mode (no GUI) to save memory

**Network Volume Strategy (Recommended):**
- Pod storage: 80GB (temporary, cheaper)
- Network Volume: 50GB (persistent, for checkpoints/datasets)
- Total effective: 130GB at lower cost

### Launch Instance
1. Go to RunPod dashboard → **Pods** → **Deploy**
2. Select GPU type:
   - **A5000 (24GB)**: Best cost/performance for most RL training
   - **RTX 4090 (24GB)**: Fastest for single-GPU, good value
   - **A6000 (48GB)**: If you need very large batch sizes (num_envs > 8192)
3. Choose template: **UV 0.7.2 - Cuda 12.6 - Ubuntu 24.04**
4. Set disk space:
   - **Minimum: 80GB** (training only)
   - **Recommended: 100GB** (with buffer)
5. Optional: Attach Network Volume (50GB) for persistent storage
6. Enable **Expose HTTP Ports** and **Expose TCP Ports**
7. Deploy and wait for pod to start

### Connect via SSH
```bash
# Get SSH connection string from RunPod dashboard
ssh root@<pod-id>-<port>.proxy.runpod.net -p <ssh-port>
```

## Step 2: Run the Setup Script

### Download and Execute
```bash
# Download the setup script
wget https://gist.githubusercontent.com/YOUR_GIST/setup_runpod.sh
# OR if you have it locally, upload via scp

# Make executable
chmod +x setup_runpod.sh

# Run the script (this will take 30-60 minutes)
./setup_runpod.sh
```

### What the Script Does
1. **System Updates**: Updates Ubuntu packages and installs dependencies
2. **Isaac Sim**: Downloads and installs NVIDIA Isaac Sim 4.2.0
3. **Isaac Lab**: Clones and sets up Isaac Lab with RL dependencies
4. **ROS 2**: Installs ROS 2 Kilted (latest LTS on Ubuntu 22.04)
5. **Gazebo**: Installs Gazebo Harmonic with ROS 2 integration
6. **Environment**: Configures paths and creates activation scripts

## Step 3: Verify Installation

### Test Isaac Sim
```bash
# Source the environment
source ~/.isaac_env

# Launch Isaac Sim headless (no GUI)
cd ~/.local/share/ov/pkg/isaac-sim-4.2.0
./python.sh standalone_examples/api/omni.isaac.core/add_cubes.py
```

### Test Isaac Lab
```bash
# Activate Isaac Lab environment
source ~/Isaac/IsaacLab/isaaclab.sh

# Run a simple Isaac Lab example
cd ~/Isaac/IsaacLab
./isaaclab.sh -p source/standalone/workflows/rl_games/train.py \
  --task Isaac-Cartpole-v0 --headless
```

### Test ROS 2
```bash
# Source ROS 2 Jazzy (Ubuntu 24.04 default)
source /opt/ros/jazzy/setup.bash

# Check ROS 2 installation
ros2 doctor

# Run demo nodes
ros2 run demo_nodes_cpp talker &
ros2 run demo_nodes_cpp listener
```

### Test Gazebo
```bash
# Source ROS 2 and Gazebo
source /opt/ros/jazzy/setup.bash

# Launch Gazebo
gz sim shapes.sdf
```

### Test ROS 2 + Gazebo Integration
```bash
source /opt/ros/jazzy/setup.bash

# Launch with ROS-GZ bridge
ros2 launch ros_gz_sim gz_sim.launch.py gz_args:="shapes.sdf"
```

## Step 4: Configure Remote Access (Optional)

### Port Forwarding for Streaming
If you need GUI access to Isaac Sim or Gazebo:

**Option A: VNC Server**
```bash
# Install VNC server
apt-get install -y tigervnc-standalone-server tigervnc-common

# Start VNC server
vncserver :1 -geometry 1920x1080 -depth 24

# Access via VNC client on port 5901
```

**Option B: NoVNC (Web-based)**
```bash
# Install noVNC
apt-get install -y novnc websockify

# Start noVNC
websockify --web=/usr/share/novnc/ 6080 localhost:5901
```

Access via browser: `http://<pod-id>-6080.proxy.runpod.net`

### Isaac Sim Streaming
Isaac Sim has built-in streaming via Omniverse Streaming Client:
```bash
# Enable streaming in Isaac Sim
./python.sh -m omni.isaac.kit --enable omni.isaac.streaming
```

## Step 5: Post-Installation Configuration

### Create Workspace Structure
```bash
# Create your robotics workspace
mkdir -p ~/ros2_ws/src
cd ~/ros2_ws
colcon build
source install/setup.bash
```

### Configure Isaac Lab for Your Project
```bash
cd ~/Isaac/IsaacLab
# Create your custom environment
mkdir -p source/extensions/omni.isaac.lab_tasks/omni/isaac/lab_tasks/custom
```

### Set Up Persistent Environment
Add to `~/.bashrc`:
```bash
# Add at the end of ~/.bashrc
source /opt/ros/jazzy/setup.bash
source ~/ros2_ws/install/setup.bash
export ISAAC_SIM_PATH=~/.local/share/ov/pkg/isaac-sim-4.2.0
```

## Step 6: Running Your Projects

### Example: Isaac Lab RL Training
```bash
source ~/Isaac/IsaacLab/isaaclab.sh
cd ~/Isaac/IsaacLab

# Train with PPO
./isaaclab.sh -p source/standalone/workflows/rl_games/train.py \
  --task Isaac-Velocity-Flat-Anymal-C-v0 \
  --num_envs 4096 \
  --headless
```

### Example: ROS 2 + Gazebo Simulation
```bash
source /opt/ros/jazzy/setup.bash

# Launch your custom world
ros2 launch your_package your_launch_file.py
```

### Example: Isaac Sim with ROS 2
```bash
source ~/.isaac_env
source /opt/ros/jazzy/setup.bash

# Run Isaac Sim with ROS 2 bridge
cd $ISAAC_SIM_PATH
./python.sh standalone_examples/api/omni.isaac.ros2_bridge/camera.py
```

## Troubleshooting

### Isaac Sim Issues

**Problem**: NVIDIA driver not found
```bash
# Check driver
nvidia-smi

# If missing, install (RunPod usually has this)
apt-get install -y nvidia-driver-535
```

**Problem**: Isaac Sim crashes on startup
- Ensure GPU has 24GB+ VRAM
- Run in headless mode: `--headless`
- Check logs in `~/.nvidia-omniverse/logs/`

### Gazebo Issues

**Problem**: Gazebo GUI doesn't start
```bash
# Install missing dependencies
apt-get install -y libqt5core5a libqt5gui5 libqt5widgets5

# Try running with verbose
gz sim -v 4 shapes.sdf
```

**Problem**: ROS-GZ bridge not working
```bash
# Reinstall ros-gz
apt-get install --reinstall ros-jazzy-ros-gz
```

### ROS 2 Issues

**Problem**: Package not found
```bash
# Update rosdep
rosdep update
rosdep install --from-paths src --ignore-src -r -y
```

**Problem**: DDS communication issues
```bash
# Use Cyclone DDS instead of FastDDS
export RMW_IMPLEMENTATION=rmw_cyclonedds_cpp
```

### Performance Optimization

**GPU Memory**
```bash
# Monitor GPU usage
watch -n 1 nvidia-smi

# For Isaac Lab, reduce number of environments if OOM
--num_envs 2048  # instead of 4096
```

**CPU Usage**
```bash
# Limit CPU cores for specific processes
taskset -c 0-7 ./your_command
```

## Data Persistence

### Important Directories to Backup
- `~/Isaac/IsaacLab/logs/` - Training logs and checkpoints
- `~/ros2_ws/` - Your ROS 2 workspace
- Custom scripts and configurations

### Use RunPod Network Volumes
1. Create a network volume in RunPod dashboard
2. Mount it to your pod at `/workspace`
3. Store important data there (persists across pod restarts)

```bash
# Symlink logs to network volume
ln -s /workspace/isaac_logs ~/Isaac/IsaacLab/logs
```

## Next Steps

### For AIC Challenge
```bash
# Clone AIC evaluation repo
cd ~
git clone https://github.com/intrinsic-ai/aic_eval.git
cd aic_eval

# Follow AIC setup with Pixi
curl -fsSL https://pixi.sh/install.sh | bash
pixi install
```

### For Custom Environments
```bash
# Set up your own Isaac Lab tasks
cd ~/Isaac/IsaacLab/source/extensions/omni.isaac.lab_tasks
# Follow Isaac Lab documentation for custom envs
```

### Integration Tips
- Use **Isaac Sim** for high-fidelity physics and rendering
- Use **Gazebo** for ROS 2-native simulation workflows
- Use **Isaac Lab** for GPU-accelerated RL training
- Bridge between them using ROS 2 topics/services

## Resource Links

- [Isaac Sim Docs](https://docs.omniverse.nvidia.com/isaacsim/latest/)
- [Isaac Lab GitHub](https://github.com/isaac-sim/IsaacLab)
- [ROS 2 Jazzy Docs](https://docs.ros.org/en/jazzy/)
- [Gazebo Harmonic Docs](https://gazebosim.org/docs/harmonic)
- [RunPod Documentation](https://docs.runpod.io/)

## Notes

- This setup is tested on **Ubuntu 24.04** with CUDA 12.6+
- **ROS 2 Jazzy** is the default distro for Ubuntu 24.04 (Noble Numbat)
- Total installation time: ~45-60 minutes
- Disk space required: **80-100GB** minimum
- Isaac Sim requires NVIDIA GPU with 24GB+ VRAM for complex scenes
- For AIC challenge, you'll also need to set up Distrobox as per competition requirements
- Use Network Volumes for persistent checkpoint storage to minimize pod storage costs
