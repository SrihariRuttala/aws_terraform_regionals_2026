# Deployment Guide - Cyber Competition Infrastructure

## Pre-Deployment Checklist

### 1. Prepare AMI Snapshots

#### Windows Server 2022 - AD Domain Controller
```powershell
# On a fresh Windows Server 2022 instance:

# Install AD DS role (DO NOT promote yet)
Install-WindowsFeature -Name AD-Domain-Services -IncludeManagementTools

# Set Administrator password to a known value
net user Administrator "YourChosenPassword123!"

# Verify AD DS role is installed
Get-WindowsFeature -Name AD-Domain-Services

# Create AMI from AWS Console
# Name: win2022-adds-snapshot
# DON'T use Sysprep for this snapshot
```

#### Windows Server 2022 - Client
```powershell
# On a fresh Windows Server 2022 instance:

# Set Administrator password (same as DC for simplicity)
net user Administrator "YourChosenPassword123!"

# No additional configuration needed

# Create AMI from AWS Console
# Name: win2022-client-snapshot
```

#### Ubuntu 24.04 - Client
```bash
# On a fresh Ubuntu 24.04 instance:

# Install AD tools
sudo apt update
sudo apt install -y realmd sssd sssd-tools adcli krb5-user packagekit samba-common-bin

# Enable SSH password authentication
sudo sed -i 's/PasswordAuthentication no/PasswordAuthentication yes/' /etc/ssh/sshd_config
sudo systemctl restart sshd

# Set ubuntu user password
echo "ubuntu:P@ssw0rd" | sudo chpasswd

# Verify
sudo sssctl domain-list  # Should run without error

# Create AMI from AWS Console
# Name: ubuntu2404-ad-tools-snapshot
```

### 2. AWS Prerequisites

```bash
# Create key pair (if not exists)
aws ec2 create-key-pair \
  --key-name competition-key \
  --query 'KeyMaterial' \
  --output text > competition-key.pem

chmod 400 competition-key.pem

# Note your AMI IDs
aws ec2 describe-images \
  --owners self \
  --query 'Images[*].[Name,ImageId]' \
  --output table
```

## Deployment Steps

### Step 1: Configure Variables

```bash
# Navigate to project directory
cd cyber-competition-infra

# Copy example configuration
cp terraform.tfvars.example terraform.tfvars

# Edit with your actual values
nano terraform.tfvars
```

Required configuration in `terraform.tfvars`:
```hcl
num_competitors        = 10
allowed_cidr          = "203.0.113.0/24"  # Your competition venue IP range
aws_region            = "us-east-1"
dc_ami                = "ami-0abcdef1234567890"  # Your DC AMI
win_client_ami        = "ami-0abcdef1234567891"  # Your Win Client AMI
linux_client_ami      = "ami-0abcdef1234567892"  # Your Ubuntu AMI
key_pair_name         = "competition-key"
windows_admin_password = "YourChosenPassword123!"
```

### Step 2: Initialize Terraform

```bash
# Initialize Terraform and download providers
terraform init

# Expected output:
# Terraform has been successfully initialized!
```

### Step 3: Validate Configuration

```bash
# Validate syntax
terraform validate

# Format files
terraform fmt -recursive

# Check what will be created
terraform plan
```

Review the plan output:
- Should show 10 VPCs, 10 subnets
- 30 EC2 instances (3 per competitor)
- Security groups
- Route tables and IGW

### Step 4: Deploy Infrastructure

```bash
# Deploy with auto-approve (or remove flag for confirmation)
terraform apply -auto-approve

# This will take approximately 10-15 minutes
# DC promotion takes additional 5-7 minutes per instance
```

Expected output:
```
Apply complete! Resources: 73 added, 0 changed, 0 destroyed.

Outputs:

deployment_summary = {
  region              = "us-east-1"
  total_competitors   = 10
  total_instances     = 30
  vpc_cidr           = "10.0.0.0/16"
}

output_files = {
  csv      = "./outputs/competitors.csv"
  json     = "./outputs/competitors.json"
  markdown = "./outputs/competitors.md"
}
```

### Step 5: Verify Deployment

```bash
# Check generated credential files
ls -lh outputs/

# View credentials (markdown format)
cat outputs/competitors.md

# Check specific competitor
jq '.competitors[] | select(.id=="01")' outputs/competitors.json
```

### Step 6: Test Access

Test one competitor environment:

```bash
# Get Competitor 01 credentials
COMP_01_DC_IP=$(jq -r '.competitors[0].dc_public_ip' outputs/competitors.json)
COMP_01_WIN_IP=$(jq -r '.competitors[0].win_client_public_ip' outputs/competitors.json)
COMP_01_LIN_IP=$(jq -r '.competitors[0].linux_client_public_ip' outputs/competitors.json)

echo "DC: $COMP_01_DC_IP"
echo "Windows Client: $COMP_01_WIN_IP"
echo "Linux Client: $COMP_01_LIN_IP"

# Test SSH to Linux
ssh ubuntu@$COMP_01_LIN_IP
# Password: P@ssw0rd

# Test RDP to Windows (use RDP client)
# Server: $COMP_01_DC_IP
# User: Administrator
# Password: YourChosenPassword123!
```

### Step 7: Verify DC Promotion

Wait 10-15 minutes after apply, then test:

```bash
# SSH to Linux client
ssh ubuntu@$COMP_01_LIN_IP

# Test DNS resolution to DC (should resolve)
nslookup securecorp.local 10.0.1.X  # Replace X with DC private IP

# Test AD reachability
realm discover securecorp.local
```

## Post-Deployment

### Distribute Credentials

```bash
# Option 1: Email markdown table
cat outputs/competitors.md | mail -s "Competition Credentials" organizer@example.com

# Option 2: Print individual credentials
for i in {0..9}; do
  echo "Competitor $(printf %02d $((i+1))):" > competitor-$((i+1)).txt
  jq -r ".competitors[$i] | 
    \"DC IP: \(.dc_public_ip)\n\" +
    \"Win Client IP: \(.win_client_public_ip)\n\" +
    \"Linux Client IP: \(.linux_client_public_ip)\n\" +
    \"Windows Password: \(.windows_admin_password)\n\" +
    \"Ubuntu Password: \(.ubuntu_password)\"
  " outputs/competitors.json >> competitor-$((i+1)).txt
done

# Option 3: Generate QR codes (requires qrencode)
# for i in {0..9}; do
#   jq -r ".competitors[$i]" outputs/competitors.json | qrencode -o competitor-$((i+1))-qr.png
# done
```

### Monitor Deployment

```bash
# Check instance status
aws ec2 describe-instances \
  --filters "Name=tag:Name,Values=competitor-*" \
  --query 'Reservations[].Instances[].[Tags[?Key==`Name`].Value|[0],State.Name,PublicIpAddress]' \
  --output table

# Check DC promotion logs (via Session Manager or RDP)
# On DC: C:\ProgramData\Amazon\EC2-Windows\Launch\Log\UserdataExecution.log
```

## Troubleshooting

### Issue: DC Promotion Failed

**Symptoms:** Can't join clients to domain, DNS not resolving

**Solution:**
```powershell
# RDP to DC, check promotion status
Get-ADDomain -ErrorAction SilentlyContinue

# If failed, manually promote
Install-ADDSForest `
  -DomainName "securecorp.local" `
  -SafeModeAdministratorPassword (ConvertTo-SecureString "P@ssw0rd" -AsPlainText -Force) `
  -InstallDns:$true `
  -Force:$true

# Check DNS
nslookup securecorp.local 127.0.0.1
```

### Issue: Can't RDP to Windows

**Check:**
1. Security group allows RDP from your IP
2. Instance is running
3. Windows Firewall isn't blocking (shouldn't be in base AMI)

```bash
# Verify security group
aws ec2 describe-security-groups \
  --group-ids $(terraform output -json | jq -r '.security_groups.value.windows_sg_id') \
  --query 'SecurityGroups[].IpPermissions'

# Update allowed_cidr if needed
# Edit terraform.tfvars, then:
terraform apply -target=module.security
```

### Issue: Ubuntu SSH Not Working

**Check:**
```bash
# Verify SSH is enabled in AMI
# Connect via Session Manager if SSH fails
aws ssm start-session --target <instance-id>

# Inside instance:
sudo systemctl status sshd
sudo grep PasswordAuthentication /etc/ssh/sshd_config
```

## Cleanup

### Destroy Single Competitor

```bash
# Not directly supported, but you can:
# 1. Modify num_competitors in terraform.tfvars
# 2. Run terraform apply (will destroy excess)

# Or manually via AWS Console
```

### Destroy Everything

```bash
# Remove all resources
terraform destroy

# Confirm with 'yes'

# Verify cleanup
aws ec2 describe-instances \
  --filters "Name=tag:Name,Values=competitor-*" \
  --query 'Reservations[].Instances[].State.Name'
```

## Cost Optimization

### Reduce Costs During Setup
```hcl
# In terraform.tfvars, use smaller instances for testing:
dc_instance_type           = "t3.micro"   # Not recommended for production
win_client_instance_type   = "t3.micro"
linux_client_instance_type = "t3.micro"
num_competitors           = 2             # Test with fewer
```

### Stop Instances When Not in Use
```bash
# Stop all instances (preserves data, reduces cost to EBS only)
aws ec2 stop-instances \
  --instance-ids $(aws ec2 describe-instances \
    --filters "Name=tag:Name,Values=competitor-*" \
    --query 'Reservations[].Instances[].InstanceId' \
    --output text)

# Start before competition
aws ec2 start-instances \
  --instance-ids $(aws ec2 describe-instances \
    --filters "Name=tag:Name,Values=competitor-*" \
    --query 'Reservations[].Instances[].InstanceId' \
    --output text)
```

## Timeline Recommendations

- **T-7 days**: Create and test AMI snapshots
- **T-3 days**: Deploy infrastructure, verify DC promotion
- **T-2 days**: Test end-to-end (RDP, SSH, domain join)
- **T-1 day**: Print/distribute credentials
- **T-0 (Competition Day)**: Verify all systems accessible
- **T+1 day**: Destroy infrastructure to stop costs

## Support Contacts

- Terraform Issues: Check `terraform.log`
- AWS Issues: Check CloudWatch Logs
- Application Issues: Check instance system logs
