# Isaac Sim 4.5.0 Installation Guide for RunPod

## Quick Reference

**Script Configuration:**
- Isaac Sim Version: **4.5.0** (Latest Stable - February 2025)
- Ubuntu: **24.04 (Noble)**
- ROS 2: **Jazzy**
- Gazebo: **Harmonic**
- CUDA: **12.6**
- Template: **UV 0.7.2**

---

## Table of Contents

1. [Isaac Sim Version Overview](#isaac-sim-version-overview)
2. [Installation Methods](#installation-methods)
3. [Docker Installation (Recommended)](#docker-installation-recommended)
4. [Omniverse Launcher Installation](#omniverse-launcher-installation)
5. [pip Installation](#pip-installation)
6. [Post-Installation Setup](#post-installation-setup)
7. [Verification & Testing](#verification--testing)
8. [Isaac Lab Integration](#isaac-lab-integration)
9. [Troubleshooting](#troubleshooting)
10. [Version Migration Guide](#version-migration-guide)

---

## Isaac Sim Version Overview

### Available Versions

| Version | Release Date | Status | Use Case |
|---------|-------------|--------|----------|
| **4.5.0** | February 2025 | ✅ Latest Stable | **Recommended** - Best features, Isaac Lab optimized |
| 4.2.0 | November 2024 | 🔄 LTS | Production deployments, tested workflows |
| 4.1.0 | August 2024 | ⚠️ Deprecated | Upgrade to 4.2.0+ |
| 2023.1.1 | 2023 | ❌ Legacy | Legacy projects only |

### Why Isaac Sim 4.5.0?

✅ **Advantages:**
- Full ROS 2 Jazzy support (Ubuntu 24.04)
- Improved Isaac Lab API compatibility
- Better GPU memory management
- Enhanced headless rendering performance
- Updated USD/PhysX libraries
- Improved Docker container support
- Better Python 3.12 compatibility

⚠️ **Considerations:**
- Newer version, fewer community examples for specific edge cases
- Some third-party extensions may not be updated yet
- Requires CUDA 12.x (which you have)

### System Requirements

**Minimum:**
- GPU: NVIDIA RTX 2080 Ti (11GB VRAM)
- RAM: 16GB
- Storage: 30GB for Isaac Sim
- CUDA: 12.0+

**Recommended (Your Setup):**
- GPU: RTX A5000 (24GB VRAM) ✅
- RAM: 32GB+ ✅
- Storage: 80GB total ✅
- CUDA: 12.6 ✅

---

## Installation Methods

### Comparison Matrix

| Method | Ease | Size | Performance | Updates | Best For |
|--------|------|------|-------------|---------|----------|
| **Docker** | ⭐⭐⭐⭐⭐ | ~15GB | ⭐⭐⭐⭐ | Easy | **RunPod/Cloud** |
| **Omniverse Launcher** | ⭐⭐⭐ | ~30GB | ⭐⭐⭐⭐⭐ | GUI-based | Local workstations |
| **pip install** | ⭐⭐ | ~25GB | ⭐⭐⭐⭐ | Command-line | CI/CD pipelines |
| **Manual Download** | ⭐⭐ | ~30GB | ⭐⭐⭐⭐⭐ | Manual | Air-gapped systems |

---

## Docker Installation (Recommended)

### Why Docker for RunPod?

✅ **Advantages:**
- Pre-configured environment
- Easy to start/stop
- Smaller disk footprint (~15GB vs ~30GB)
- Isolated from host system
- Easy version switching
- No dependency conflicts

### Step 1: Pull the Image

```bash
# Latest stable (4.5.0)
docker pull nvcr.io/nvidia/isaac-sim:4.5.0

# Or use 'latest' tag (cutting edge)
docker pull nvcr.io/nvidia/isaac-sim:latest

# Or specific version
docker pull nvcr.io/nvidia/isaac-sim:4.2.0
```

**Size:** ~15GB download, ~20GB unpacked

**Time:** ~10-15 minutes on RunPod

### Step 2: Basic Usage

```bash
# Run Isaac Sim interactively
docker run --gpus all -it --rm \
  nvcr.io/nvidia/isaac-sim:4.5.0

# With workspace mounting
docker run --gpus all -it --rm \
  -v ~/workspace:/workspace \
  -v ~/Isaac/IsaacLab:/IsaacLab \
  nvcr.io/nvidia/isaac-sim:4.5.0

# Headless mode (no GUI)
docker run --gpus all -it --rm \
  -e OMNI_SERVER=headless \
  nvcr.io/nvidia/isaac-sim:4.5.0
```

### Step 3: Create Convenient Alias

Already included in the setup script:

```bash
# In ~/.isaac_env (auto-created by setup script)
alias isaac_sim_docker='docker run --gpus all -it --rm \
  -v ~/workspace:/workspace \
  nvcr.io/nvidia/isaac-sim:4.5.0'

# Usage
source ~/.isaac_env
isaac_sim_docker
```

### Step 4: Run Isaac Sim Scripts

```bash
# Run a Python script
docker run --gpus all -it --rm \
  -v ~/workspace:/workspace \
  nvcr.io/nvidia/isaac-sim:4.5.0 \
  /isaac-sim/python.sh /workspace/my_script.py

# With Isaac Lab
docker run --gpus all -it --rm \
  -v ~/Isaac/IsaacLab:/IsaacLab \
  nvcr.io/nvidia/isaac-sim:4.5.0 \
  /isaac-sim/python.sh /IsaacLab/source/standalone/workflows/rl_games/train.py \
  --task Isaac-Cartpole-v0 --headless
```

### Advanced Docker Usage

**1. Persistent Container (Keep Running)**
```bash
# Start container in background
docker run -d --name isaac-sim-dev \
  --gpus all \
  -v ~/workspace:/workspace \
  nvcr.io/nvidia/isaac-sim:4.5.0 \
  tail -f /dev/null

# Execute commands in running container
docker exec -it isaac-sim-dev /isaac-sim/python.sh my_script.py

# Stop when done
docker stop isaac-sim-dev
docker rm isaac-sim-dev
```

**2. With ROS 2 Bridge**
```bash
docker run --gpus all -it --rm \
  --network host \
  -e ROS_DOMAIN_ID=0 \
  -v ~/workspace:/workspace \
  nvcr.io/nvidia/isaac-sim:4.5.0
```

**3. With Custom Environment**
```bash
docker run --gpus all -it --rm \
  -e ISAAC_SIM_LOG_LEVEL=INFO \
  -e OMNI_SERVER=headless \
  -e ACCEPT_EULA=Y \
  nvcr.io/nvidia/isaac-sim:4.5.0
```

---

## Omniverse Launcher Installation

### Step 1: Download Launcher

```bash
cd ~
wget https://install.launcher.omniverse.nvidia.com/installers/omniverse-launcher-linux.AppImage
chmod +x omniverse-launcher-linux.AppImage
```

### Step 2: Run Launcher

```bash
./omniverse-launcher-linux.AppImage
```

**Note:** Requires GUI access. For RunPod, you'll need:
- VNC setup, or
- X11 forwarding via SSH (`ssh -X`), or
- Use Docker method instead

### Step 3: Install Isaac Sim

1. Sign in with NVIDIA account
2. Go to **Exchange** tab
3. Search for "Isaac Sim"
4. Click **Isaac Sim 4.5.0**
5. Click **Install**
6. Wait for download (~30GB, 20-30 minutes)

### Installation Path

Default: `~/.local/share/ov/pkg/isaac-sim-4.5.0`

This is already configured in the setup script's `~/.isaac_env` file.

---

## pip Installation

### Method 1: From NVIDIA PyPI (Requires NGC Credentials)

```bash
# Set up NGC credentials first
export NGC_API_KEY="your_ngc_api_key_here"

# Install Isaac Sim
pip install --break-system-packages isaacsim \
  --extra-index-url https://pypi.nvidia.com
```

**Get NGC API Key:**
1. Go to https://ngc.nvidia.com/
2. Sign in
3. Click profile → Setup → Generate API Key

### Method 2: Offline Installation

If you have the `.whl` file:

```bash
pip install --break-system-packages isaac-sim-4.5.0-py3-none-any.whl
```

### Limitations

⚠️ pip installation may have:
- Incomplete asset libraries
- Missing Omniverse dependencies
- Limited GUI support
- Better suited for headless workflows

**Recommendation:** Use Docker or Omniverse Launcher instead.

---

## Post-Installation Setup

### Verify Installation

```bash
# Run the check script
~/check_setup.sh

# Should show:
# ✓ Isaac Sim 4.5.0 installed
# or
# ✓ Isaac Sim Docker image found
```

### Test Isaac Sim

**Docker:**
```bash
docker run --gpus all -it --rm \
  nvcr.io/nvidia/isaac-sim:4.5.0 \
  /isaac-sim/python.sh -c "print('Isaac Sim 4.5.0 works!')"
```

**Native Installation:**
```bash
source ~/.isaac_env
$ISAAC_SIM_PATH/python.sh -c "print('Isaac Sim 4.5.0 works!')"
```

### Run Sample Scripts

**Docker:**
```bash
docker run --gpus all -it --rm \
  nvcr.io/nvidia/isaac-sim:4.5.0 \
  /isaac-sim/python.sh /isaac-sim/standalone_examples/api/omni.isaac.core/add_cubes.py
```

**Native:**
```bash
cd ~/.local/share/ov/pkg/isaac-sim-4.5.0
./python.sh standalone_examples/api/omni.isaac.core/add_cubes.py
```

### Environment Variables

Already set in `~/.isaac_env` (created by setup script):

```bash
export ISAAC_SIM_PATH=~/.local/share/ov/pkg/isaac-sim-4.5.0
export PYTHONPATH=$ISAAC_SIM_PATH/exts/omni.isaac.kit/pip_prebundle:$PYTHONPATH
export CARB_APP_PATH=$ISAAC_SIM_PATH/kit
export LD_LIBRARY_PATH=$ISAAC_SIM_PATH/exts/omni.isaac.core/pip_prebundle:$LD_LIBRARY_PATH
```

Source it:
```bash
source ~/.isaac_env
```

---

## Verification & Testing

### GPU Check

```bash
# Inside Isaac Sim Docker container or native
nvidia-smi

# Should show:
# - Your GPU (RTX A5000, RTX 4090, etc.)
# - CUDA Version 12.x
# - GPU memory available
```

### Run Isaac Sim Examples

**1. Create Cubes (Basic Test)**
```bash
# Docker
docker run --gpus all -it --rm \
  nvcr.io/nvidia/isaac-sim:4.5.0 \
  /isaac-sim/python.sh /isaac-sim/standalone_examples/api/omni.isaac.core/add_cubes.py

# Native
$ISAAC_SIM_PATH/python.sh \
  $ISAAC_SIM_PATH/standalone_examples/api/omni.isaac.core/add_cubes.py
```

**2. Robot Simulation**
```bash
# Docker
docker run --gpus all -it --rm \
  nvcr.io/nvidia/isaac-sim:4.5.0 \
  /isaac-sim/python.sh /isaac-sim/standalone_examples/api/omni.isaac.franka/follow_target.py
```

**3. Headless Rendering Test**
```bash
docker run --gpus all -it --rm \
  -e OMNI_SERVER=headless \
  nvcr.io/nvidia/isaac-sim:4.5.0 \
  /isaac-sim/python.sh /isaac-sim/standalone_examples/api/omni.isaac.core/add_cubes.py
```

### Performance Benchmarks

Expected performance on RunPod A5000:

| Test | FPS | Notes |
|------|-----|-------|
| Simple scene (10 objects) | 60+ | Real-time |
| Complex robot (100+ joints) | 30-60 | Good |
| Multiple robots (10x) | 10-30 | Acceptable |
| RL training (4096 envs) | 5000+ steps/sec | Excellent |

---

## Isaac Lab Integration

### Isaac Lab + Isaac Sim 4.5.0

Isaac Lab is already installed by the setup script. Here's how to use it with Isaac Sim 4.5.0:

### Method 1: Docker Workflow

```bash
# Pull both Isaac Sim and set up Isaac Lab
docker pull nvcr.io/nvidia/isaac-sim:4.5.0

# Run Isaac Lab training with Isaac Sim backend
cd ~/Isaac/IsaacLab

# Use Isaac Sim Docker as simulator
docker run --gpus all -it --rm \
  -v ~/Isaac/IsaacLab:/IsaacLab \
  nvcr.io/nvidia/isaac-sim:4.5.0 \
  /isaac-sim/python.sh /IsaacLab/source/standalone/workflows/rl_games/train.py \
  --task Isaac-Cartpole-v0 \
  --num_envs 4096 \
  --headless
```

### Method 2: Native Workflow

```bash
# Set Isaac Sim path
source ~/.isaac_env

# Configure Isaac Lab to use your Isaac Sim installation
cd ~/Isaac/IsaacLab
export ISAAC_SIM_PATH=~/.local/share/ov/pkg/isaac-sim-4.5.0

# Run training
./isaaclab.sh -p source/standalone/workflows/rl_games/train.py \
  --task Isaac-Velocity-Flat-Anymal-C-v0 \
  --num_envs 4096 \
  --headless
```

### Compatibility Notes

Isaac Lab version compatibility with Isaac Sim:

| Isaac Lab | Isaac Sim 4.5.0 | Isaac Sim 4.2.0 | Isaac Sim 2023.1.1 |
|-----------|-----------------|-----------------|-------------------|
| Latest (main) | ✅ Recommended | ✅ Supported | ⚠️ Limited |
| v1.2.0 | ✅ Supported | ✅ Recommended | ❌ Not supported |
| v1.0.0 | ⚠️ May work | ✅ Supported | ⚠️ Limited |

### Update Isaac Lab for 4.5.0

```bash
cd ~/Isaac/IsaacLab
git pull origin main
./isaaclab.sh --install
```

---

## Troubleshooting

### Common Issues & Solutions

#### 1. Docker: "could not select device driver"

**Problem:**
```
docker: Error response from daemon: could not select device driver "" with capabilities: [[gpu]].
```

**Solution:**
```bash
# Install nvidia-container-toolkit
distribution=$(. /etc/os-release;echo $ID$VERSION_ID)
curl -s -L https://nvidia.github.io/nvidia-docker/gpgkey | sudo apt-key add -
curl -s -L https://nvidia.github.io/nvidia-docker/$distribution/nvidia-docker.list | \
  sudo tee /etc/apt/sources.list.d/nvidia-docker.list

sudo apt-get update
sudo apt-get install -y nvidia-container-toolkit
sudo systemctl restart docker

# Test
docker run --rm --gpus all nvidia/cuda:12.0-base nvidia-smi
```

#### 2. "ImportError: libpython3.10.so.1.0"

**Problem:** Python version mismatch

**Solution:**
```bash
# Use Isaac Sim's bundled Python
# Don't use system Python

# Docker: Already handled
# Native: Use ./python.sh, not python3
```

#### 3. Out of Memory (OOM)

**Problem:** GPU runs out of memory during training

**Solution:**
```bash
# Reduce number of parallel environments
--num_envs 2048  # Instead of 4096

# Use smaller batch sizes
--batch_size 512

# Enable gradient checkpointing
--use_checkpointing

# Monitor GPU usage
watch -n 1 nvidia-smi
```

#### 4. Headless Mode Not Working

**Problem:** GUI windows appear even with `--headless`

**Solution:**
```bash
# Set environment variable
export OMNI_SERVER=headless

# Or in Docker
docker run -e OMNI_SERVER=headless ...
```

#### 5. Slow Performance

**Problem:** Low FPS or slow training

**Solutions:**
```bash
# 1. Check GPU utilization
nvidia-smi dmon -s u

# 2. Reduce physics substeps
# In your config: cfg.sim.substeps = 1

# 3. Use smaller observation buffers
# 4. Enable GPU pipeline (already default in 4.5.0)
# 5. Use Docker instead of native (sometimes faster)
```

#### 6. ROS 2 Bridge Issues

**Problem:** Isaac Sim can't connect to ROS 2

**Solution:**
```bash
# Make sure ROS 2 is sourced
source /opt/ros/jazzy/setup.bash

# Use host networking in Docker
docker run --network host ...

# Set ROS_DOMAIN_ID
export ROS_DOMAIN_ID=0

# Check ROS 2 topics
ros2 topic list
```

### Getting Help

**Official Resources:**
- Documentation: https://docs.omniverse.nvidia.com/isaacsim/latest/
- Forums: https://forums.developer.nvidia.com/c/omniverse/simulation/69
- GitHub Issues: https://github.com/isaac-sim/IsaacLab/issues

**Check Logs:**
```bash
# Docker logs
docker logs <container_id>

# Native installation logs
~/.nvidia-omniverse/logs/Isaac-Sim/4.5.0/

# Isaac Lab logs
~/Isaac/IsaacLab/logs/
```

---

## Version Migration Guide

### Upgrading from 4.2.0 → 4.5.0

**Breaking Changes:**
- Some API function signatures changed
- Updated USD schema (may need scene file updates)
- PhysX 5.4 (from 5.3) - simulation results may differ slightly

**Migration Steps:**

```bash
# 1. Pull new Docker image
docker pull nvcr.io/nvidia/isaac-sim:4.5.0

# 2. Update Isaac Lab
cd ~/Isaac/IsaacLab
git pull origin main
./isaaclab.sh --install

# 3. Test your workflows
./isaaclab.sh -p your_script.py --task YourTask-v0

# 4. Update configs if needed
# Check for deprecated parameters in your YAML files
```

**API Changes:**
```python
# Old (4.2.0)
from omni.isaac.core.utils.nucleus import get_assets_root_path

# New (4.5.0) - Same, but some helper functions updated
from omni.isaac.core.utils.nucleus import get_assets_root_path_async
```

### Downgrading 4.5.0 → 4.2.0

If you need to go back:

```bash
# Docker: Just use older image
docker pull nvcr.io/nvidia/isaac-sim:4.2.0

# Update environment
sed -i 's/4.5.0/4.2.0/g' ~/.isaac_env
source ~/.isaac_env

# May need to revert Isaac Lab changes
cd ~/Isaac/IsaacLab
git checkout <older_commit>
```

---

## Quick Command Reference

### Docker Commands

```bash
# Pull image
docker pull nvcr.io/nvidia/isaac-sim:4.5.0

# Run interactive
docker run --gpus all -it --rm nvcr.io/nvidia/isaac-sim:4.5.0

# Run script
docker run --gpus all -it --rm \
  -v ~/workspace:/workspace \
  nvcr.io/nvidia/isaac-sim:4.5.0 \
  /isaac-sim/python.sh /workspace/script.py

# List images
docker images | grep isaac-sim

# Remove image
docker rmi nvcr.io/nvidia/isaac-sim:4.5.0
```

### Isaac Lab Training

```bash
# Basic training
~/run_isaac_lab_training.sh Isaac-Cartpole-v0 4096

# Or manually
cd ~/Isaac/IsaacLab
./isaaclab.sh -p source/standalone/workflows/rl_games/train.py \
  --task Isaac-Cartpole-v0 \
  --num_envs 4096 \
  --headless
```

### Environment

```bash
# Source all environments
source ~/.bashrc

# Check Isaac Sim version
docker run --rm nvcr.io/nvidia/isaac-sim:4.5.0 \
  /isaac-sim/python.sh --version

# Verify installation
~/check_setup.sh
```

---

## Performance Optimization Tips

### 1. GPU Acceleration

```python
# In your Isaac Lab config
cfg.sim.use_gpu_pipeline = True
cfg.sim.device = "cuda:0"
cfg.sim.physx.use_gpu = True
```

### 2. Parallel Environments

```bash
# More envs = better GPU utilization (up to memory limit)
# A5000 (24GB): 4096-8192 environments
# RTX 4090 (24GB): 4096-8192 environments
# A6000 (48GB): 8192-16384 environments

--num_envs 4096  # Good starting point
```

### 3. Reduce Rendering Overhead

```bash
# Headless mode (no GUI rendering)
--headless

# Or reduce render frequency
cfg.sim.render_interval = 4  # Render every 4th frame
```

### 4. Optimize Physics

```python
cfg.sim.dt = 1.0 / 120.0  # Timestep (smaller = more accurate but slower)
cfg.sim.substeps = 1      # Physics substeps (reduce if possible)
```

---

## Next Steps

After installing Isaac Sim 4.5.0:

1. **✅ Verify Installation**
   ```bash
   ~/check_setup.sh
   ```

2. **✅ Run Basic Example**
   ```bash
   docker run --gpus all -it --rm \
     nvcr.io/nvidia/isaac-sim:4.5.0 \
     /isaac-sim/python.sh /isaac-sim/standalone_examples/api/omni.isaac.core/add_cubes.py
   ```

3. **✅ Test Isaac Lab**
   ```bash
   ~/run_isaac_lab_training.sh Isaac-Cartpole-v0 2048
   ```

4. **✅ Explore Examples**
   ```bash
   ls ~/Isaac/IsaacLab/source/standalone/workflows/
   ```

5. **✅ Start Your Project**
   - Create custom environments
   - Train RL policies
   - Build robotics applications

---

## Resources

### Official Documentation
- **Isaac Sim Docs**: https://docs.omniverse.nvidia.com/isaacsim/latest/
- **Isaac Lab Docs**: https://isaac-sim.github.io/IsaacLab/
- **ROS 2 Bridge**: https://docs.omniverse.nvidia.com/isaacsim/latest/ros2_tutorials/index.html

### Community
- **Forums**: https://forums.developer.nvidia.com/c/omniverse/simulation/69
- **Discord**: NVIDIA Omniverse Discord
- **GitHub**: https://github.com/isaac-sim/IsaacLab

### Tutorials
- **Getting Started**: https://docs.omniverse.nvidia.com/isaacsim/latest/introductory_tutorials/index.html
- **RL Training**: https://isaac-sim.github.io/IsaacLab/source/tutorials/03_envs/index.html
- **Custom Robots**: https://docs.omniverse.nvidia.com/isaacsim/latest/advanced_tutorials/tutorial_advanced_import_urdf.html

---

## Support

For issues with this setup:
1. Check `~/check_setup.sh` output
2. Review logs in `~/Isaac/IsaacLab/logs/`
3. Check RunPod GPU availability: `nvidia-smi`
4. Verify disk space: `df -h`

For Isaac Sim specific issues:
- NVIDIA Forums: https://forums.developer.nvidia.com/c/omniverse/simulation/69
- Isaac Lab Issues: https://github.com/isaac-sim/IsaacLab/issues

---

**Last Updated:** March 2026  
**Isaac Sim Version:** 4.5.0  
**Script Version:** Compatible with setup_runpod.sh
