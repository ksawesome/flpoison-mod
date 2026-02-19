# Running FLPoison on Azure (Student Guide)

## Prerequisites
- Azure account (students get free credits via Azure for Students)
- SSH client or use Azure's in-browser Cloud Shell

## Step 1: Create an Azure VM

1. Go to [Azure Portal](https://portal.azure.com)
2. Click **Create a resource** → **Virtual machines**
3. Configure:
   - **Resource group**: Create new (e.g., `flpoison-rg`)
   - **VM name**: (e.g., `flpoison-vm`)
   - **Region**: Pick closest to you
   - **Image**: Ubuntu 22.04 LTS
   - **Size**: Standard_NC4as_T4_v3 (or similar with GPU)
   - **Authentication**: SSH key pair (download `.pem` file)
4. Click **Create** and wait ~5 minutes

## Step 2: Connect to the VM

```bash
# After VM is created, get the public IP
# Then SSH in (replace IP and key path)
ssh -i /path/to/key.pem azureuser@YOUR_VM_IP

# If using Windows, use PuTTY or WSL
```

## Step 3: Run the Script

```bash
# Clone repo (if not already done)
git clone https://github.com/ksawesome/flpoison-mod
cd flpoison-mod

# Run training
bash scripts/run_on_azure_student.sh

# Or with custom config:
CONFIG=configs/basic_attack_defense.yaml bash scripts/run_on_azure_student.sh
```

## Step 4: Monitor Training

```bash
# Watch logs in real-time (if enabled in config)
tail -f logs/FedSGD/MNIST_lenet/iid/*.txt

# Check GPU usage
nvidia-smi
watch -n 1 nvidia-smi  # refresh every 1 sec
```

## Tips for Students

1. **Cost Control**: NC4as_T4_v3 = ~$0.35/hour. Stop the VM when not training:
   ```bash
   # On local machine, after disconnecting
   az vm deallocate -g flpoison-rg -n flpoison-vm
   az vm start -g flpoison-rg -n flpoison-vm  # restart later
   ```

2. **Larger Experiments**: For longer runs, use Standard_NC24s_v3 (~$2.40/hour)

3. **Transfer Results**: Download outputs to local machine:
   ```bash
   scp -i key.pem -r azureuser@YOUR_VM_IP:flpoison-mod/logs ./
   ```

4. **Budget Alert**: Set up alerts in Azure Portal to avoid surprise charges

## Troubleshooting

- **Out of memory**: Reduce `num_clients` or `batch_size` in config
- **CUDA error**: Run `nvidia-smi` to verify GPU driver
- **pip install fails**: Try `pip install --upgrade pip setuptools wheel` first
- **Permission denied on script**: Run `chmod +x scripts/run_on_azure_student.sh`

## Custom Config Example

Create your own config file (e.g., `my_experiment.yaml`):

```yaml
seed: 42
epochs: 50
algorithm: FedSGD
num_clients: 10
batch_size: 64
model: lenet
dataset: MNIST

attack: LabelFlipping
defense: Krum

attacks:
  - attack: LabelFlipping
    attack_params:
      source_label: 1
      target_label: 7
      attack_strategy: continuous

defenses:
  - defense: Krum
    defense_params:
      enable_check: False
```

Then run:
```bash
CONFIG=my_experiment.yaml bash scripts/run_on_azure_student.sh
```
