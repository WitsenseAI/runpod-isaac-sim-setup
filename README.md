# RunPod GPU Setup for Isaac Sim + Isaac Lab + ROS 2 + Gazebo

Complete setup scripts and documentation for configuring a RunPod GPU instance with:
- **Isaac Sim 4.5.0** (latest stable)
- **Isaac Lab** (RL framework)
- **ROS 2 Jazzy** (Ubuntu 24.04)
- **Gazebo Harmonic**
- **PyTorch with CUDA 12.6**

## Quick Start

1. **Provision RunPod Instance**
   - Template: UV 0.7.2 - Cuda 12.6 - Ubuntu 24.04
   - GPU: RTX A5000 or RTX 4090 (24GB VRAM)
   - Storage: 80GB pod + 50GB network volume

2. **Upload and Run Setup Script**
```bash
   chmod +x setup_runpod.sh
   ./setup_runpod.sh
```

3. **Install Isaac Sim 4.5.0**
```bash
   docker pull nvcr.io/nvidia/isaac-sim:4.5.0
```

## Documentation

- **[SETUP_STEPS.md](SETUP_STEPS.md)** - Complete installation guide
- **[ISAAC_SIM_GUIDE.md](ISAAC_SIM_GUIDE.md)** - Isaac Sim 4.5.0 installation and usage
- **[STORAGE_OPTIMIZATION.md](STORAGE_OPTIMIZATION.md)** - Cost optimization and storage guide
- **[setup_runpod.sh](setup_runpod.sh)** - Automated installation script

## Configuration

- **Isaac Sim**: 4.5.0 (latest stable)
- **Ubuntu**: 24.04 (Noble)
- **ROS 2**: Jazzy
- **Gazebo**: Harmonic
- **CUDA**: 12.6
- **Python**: 3.12

## Storage Requirements

- **Minimum**: 80GB pod storage
- **Recommended**: 80GB pod + 50GB network volume
- **Total cost**: ~$64-72/month (with 150hrs training on A5000)

## Features

✅ Automated installation of all dependencies  
✅ Ubuntu 24.04 compatibility fixes  
✅ Isaac Sim 4.5.0 Docker/native support  
✅ ROS 2 Jazzy integration  
✅ Isaac Lab RL framework  
✅ Cost optimization strategies  
✅ Multi-user SSH access guide  

## Author

WitSense AI - March 2026

## License

MIT License - Feel free to use and modify
