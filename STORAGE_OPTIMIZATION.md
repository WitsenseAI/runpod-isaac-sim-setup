# RunPod Storage & Cost Optimization Guide

## Quick Answer: **80GB Pod Storage + 50GB Network Volume**

This gives you the best balance of cost and functionality for Isaac Lab training workflows.

---

## Storage Breakdown

### Component Sizes (Actual measured)

| Component | Size | Notes |
|-----------|------|-------|
| **Base UV 0.7.2 Template** | ~15GB | Ubuntu 24.04 + CUDA 12.6 + UV |
| **Isaac Sim 4.2.0** | ~30GB | Core simulator |
| **Isaac Lab** | ~5GB | Framework code |
| **Isaac Lab Dependencies** | ~3GB | RL libraries (sb3, rl-games, rsl-rl) |
| **ROS 2 Jazzy** | ~3GB | Core packages |
| **Gazebo Harmonic** | ~2GB | Simulator |
| **PyTorch (if not in template)** | ~5GB | Usually included in UV template |
| **System overhead** | ~5GB | Logs, cache, temp files |
| **Training logs (per run)** | 2-5GB | Checkpoints + tensorboard |

### Recommended Configurations

#### **Option 1: Minimal Training Setup (80GB Pod)**
- **Cost**: Lowest
- **Use case**: Single training runs, frequent cleanup
- **Storage**: 80GB container volume
- **Strategy**: 
  - Delete old logs after each run
  - Don't use GUI (headless only)
  - Keep only latest checkpoint
- **Workflow**:
  ```bash
  # After each training run
  cd ~/Isaac/IsaacLab/logs
  rm -rf old_experiment_*/
  ```

#### **Option 2: Recommended (80GB Pod + 50GB Network Volume)** ⭐
- **Cost**: Medium, best value
- **Use case**: Multiple experiments, checkpoint persistence
- **Storage**: 
  - 80GB pod (temporary, cheaper $0.10-0.20/GB/month)
  - 50GB network volume (persistent, ~$0.10/GB/month)
- **Strategy**:
  - Keep Isaac Sim/Lab/ROS on pod storage
  - Mount network volume at `/workspace`
  - Store all training outputs on network volume
  - Checkpoints survive pod deletion
- **Setup**:
  ```bash
  # Link logs to network volume
  ln -sf /workspace/isaac_logs ~/Isaac/IsaacLab/logs
  ln -sf /workspace/datasets ~/datasets
  ```

#### **Option 3: Heavy Development (120GB Pod + 100GB Network Volume)**
- **Cost**: Highest
- **Use case**: Multiple simultaneous experiments, large datasets
- **Storage**: 
  - 120GB pod
  - 100GB network volume
- **Strategy**:
  - Multiple Isaac Sim versions
  - Large custom datasets
  - Many concurrent experiments
  - GUI/VNC enabled

---

## Cost Breakdown (Example: RTX A5000)

### GPU Pricing (varies by availability)
- **On-Demand**: ~$0.34/hr
- **Spot Instance**: ~$0.14/hr (can be interrupted)

### Storage Pricing
- **Pod Container Volume**: ~$0.10-0.20/GB/month
- **Network Volume**: ~$0.10/GB/month (persistent)

### Monthly Cost Examples

**Scenario 1: Part-time training (100 hrs/month)**
- GPU: 100 hrs × $0.34 = $34
- Storage: 80GB pod = $8-16
- **Total: ~$42-50/month**

**Scenario 2: Heavy training with persistence (200 hrs/month)**
- GPU: 200 hrs × $0.34 = $68
- Pod Storage: 80GB = $8-16
- Network Volume: 50GB = $5
- **Total: ~$81-89/month**

**Scenario 3: Using Spot Instances (200 hrs/month)**
- GPU: 200 hrs × $0.14 = $28
- Storage: 80GB pod + 50GB network = $13-21
- **Total: ~$41-49/month** (58% savings!)

---

## Storage Optimization Tips

### 1. Use Headless Mode (Save ~2GB)
```bash
# Don't install VNC/GUI components
# Run Isaac Sim with --headless flag
./isaaclab.sh -p train.py --task Isaac-Cartpole-v0 --headless
```

### 2. Aggressive Log Cleanup
```bash
# Add to training script
cat > ~/clean_logs.sh << 'EOF'
#!/bin/bash
# Keep only last 3 runs, delete rest
cd ~/Isaac/IsaacLab/logs
ls -t | tail -n +4 | xargs -r rm -rf
EOF
chmod +x ~/clean_logs.sh
```

### 3. Checkpoint Management
```python
# In your training config, limit checkpoint frequency
cfg.checkpoint_interval = 500  # Save every 500 iterations instead of 100
cfg.num_checkpoints = 3        # Keep only last 3 checkpoints
```

### 4. Use Network Volume for Data
```bash
# Mount at pod creation, then:
mkdir -p /workspace/{datasets,logs,checkpoints}
ln -sf /workspace/logs ~/Isaac/IsaacLab/logs
ln -sf /workspace/checkpoints ~/checkpoints
```

### 5. Clean PyTorch Cache
```bash
# PyTorch caches compiled kernels
rm -rf ~/.cache/torch
# Can save 2-3GB
```

### 6. Conda/Pip Cache Cleanup
```bash
pip cache purge
# UV cache (if using uv package manager)
uv cache clean
```

---

## Recommended Workflow for Cost Efficiency

### Initial Setup (Do Once)
1. Create RunPod pod with **80GB container volume**
2. Create **50GB network volume**, attach to pod
3. Run setup script
4. Configure network volume mounts

### Training Workflow
1. Start pod (charges start)
2. Run training with logs → network volume
3. Monitor with tensorboard
4. When done, **stop pod** (charges stop)
5. Checkpoints persist on network volume
6. Resume later by starting same pod

### Cost Savings Tricks

**1. Use Spot Instances**
- 60% cheaper than on-demand
- Risk: Can be interrupted
- Mitigation: Save checkpoints frequently

**2. Stop Pod When Not Training**
- You only pay for storage (~$13/month)
- Start when needed
- Resume from checkpoint

**3. Use Community Cloud (if available)**
- Sometimes cheaper than Secure Cloud
- Less reliability guarantees
- Good for experimentation

**4. Batch Your Work**
- Run multiple experiments back-to-back
- Minimize pod start/stop overhead
- Keep pod running 6-8 hours at a time

**5. Pre-download Everything**
- Save network volume snapshot after setup
- Create new pods from snapshot
- Skip 45-min installation every time

---

## Storage Decision Tree

```
Do you need GUI access?
├─ No  → Start with 80GB
│   ├─ Single experiments → 80GB pod only
│   └─ Multiple experiments → 80GB pod + 50GB network volume
│
└─ Yes → Start with 100GB
    ├─ Occasional use → 100GB pod + 50GB network volume  
    └─ Heavy development → 120GB pod + 100GB network volume
```

---

## Network Volume Setup Commands

```bash
# After attaching network volume in RunPod UI (it mounts at /workspace)

# Create directory structure
mkdir -p /workspace/{isaac_logs,datasets,checkpoints,code_backups}

# Link from home directory
ln -sf /workspace/isaac_logs ~/Isaac/IsaacLab/logs
ln -sf /workspace/datasets ~/datasets
ln -sf /workspace/checkpoints ~/checkpoints

# Verify
ls -la ~/Isaac/IsaacLab/logs  # Should show -> /workspace/isaac_logs

# Now all training outputs persist across pod deletions
```

---

## Monitoring Storage Usage

```bash
# Check overall usage
df -h /

# Check largest directories
du -sh ~/Isaac/* | sort -h

# Check Isaac Lab logs
du -sh ~/Isaac/IsaacLab/logs/*

# Check network volume
df -h /workspace
du -sh /workspace/*

# Find large files
find ~ -type f -size +1G -exec ls -lh {} \;
```

---

## When to Upgrade Storage

**Upgrade from 80GB → 100GB if:**
- Regularly hitting >90% disk usage
- Running out of space mid-training
- Need to keep >5 experiment runs
- Using GUI/VNC regularly

**Add Network Volume if:**
- Restarting pods frequently
- Need checkpoint persistence
- Running multi-day experiments
- Collaborating / sharing results

**Upgrade Network Volume if:**
- Storing large datasets (>20GB)
- Running >10 concurrent experiments
- Archiving all experiment history

---

## Final Recommendation for Your Use Case

Based on: "Isaac Sim + Isaac Lab training, cost-conscious"

### **Go with: 80GB Pod + 50GB Network Volume**

**Why:**
- ✅ Enough for all software (80GB)
- ✅ Persistent checkpoints (50GB network)
- ✅ Can run 5-10 experiments concurrently
- ✅ Survives pod deletion
- ✅ Room to grow
- ✅ ~$13-21/month storage cost
- ✅ Best cost/performance ratio

**Setup:**
```bash
# In RunPod UI:
# 1. Container Disk: 80GB
# 2. Network Volume: Create new 50GB volume OR use existing
# 3. Template: UV 0.7.2 - Cuda 12.6 - Ubuntu 24.04
# 4. GPU: RTX A5000 (24GB) or RTX 4090 (24GB)

# After SSH in:
./setup_runpod.sh
mkdir -p /workspace/isaac_logs
ln -sf /workspace/isaac_logs ~/Isaac/IsaacLab/logs
```

**Estimated Monthly Cost:**
- 150 hrs training @ $0.34/hr (on-demand A5000) = $51
- 80GB pod storage = $8-16
- 50GB network volume = $5
- **Total: ~$64-72/month**

**Cost reduction with Spot:**
- 150 hrs @ $0.14/hr = $21
- Storage = $13-21
- **Total: ~$34-42/month** (47% savings!)

---

## Questions?

**Q: Can I resize pod storage later?**
A: No, you'll need to create a new pod. That's why network volumes are valuable.

**Q: What happens to network volume if I delete pod?**
A: Network volume persists. You can attach it to a new pod.

**Q: Can I share network volume between pods?**
A: Yes, but not simultaneously. Attach to one pod at a time.

**Q: Should I use network volume for Isaac Sim?**
A: No. Keep Isaac Sim on pod storage (faster). Only data/logs on network volume.

**Q: How do I backup my network volume?**
A: RunPod doesn't have native snapshots yet. Manually rsync to local:
```bash
# From your local machine
rsync -avz root@pod:/workspace/ ./backup_workspace/
```
