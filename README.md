# Cyber Competition Infrastructure

Terraform modules for deploying isolated Windows Active Directory environments for cybersecurity competition participants.

## Architecture

Each competitor receives an isolated environment with:
- 1 Windows Server 2022 Domain Controller (securecorp.local)
- 1 Windows Server 2022 Client
- 1 Ubuntu 24.04 Client
- Dedicated subnet with air-gapped configuration

## Prerequisites

1. **AWS Account** with appropriate permissions
2. **Terraform** >= 1.0
3. **AWS CLI** configured with credentials
4. **Three AMI snapshots** prepared:
   - Windows Server 2022 with AD DS role installed (not promoted)
   - Clean Windows Server 2022
   - Ubuntu 24.04 with realmd, sssd, adcli pre-installed and SSH password auth enabled
5. **AWS Key Pair** created in the target region

## Quick Start

### 1. Clone and Configure

```bash
# Copy example tfvars
cp terraform.tfvars.example terraform.tfvars

# Edit terraform.tfvars with your values
vim terraform.tfvars
```

### 2. Required Variables

Edit `terraform.tfvars`:

```hcl
num_competitors        = 10
allowed_cidr          = "1.2.3.4/32"  # Your IP or competition venue IP
aws_region            = "us-east-1"
dc_ami                = "ami-xxxxx"
win_client_ami        = "ami-xxxxx"
linux_client_ami      = "ami-xxxxx"
key_pair_name         = "competition-key"
windows_admin_password = "YourPassword"
```

### 3. Deploy

```bash
# Initialize Terraform
terraform init

# Review the plan
terraform plan

# Deploy infrastructure
terraform apply
```

### 4. Access Credentials

After deployment, credentials are generated in three formats:

```
outputs/
├── competitors.md    # Markdown table (human-readable)
├── competitors.json  # JSON format (programmatic use)
└── competitors.csv   # CSV format (spreadsheet import)
```

## Network Architecture

```
VPC: 10.0.0.0/16
├── Competitor 01 Subnet: 10.0.1.0/24
│   ├── DC: 10.0.1.x (Public IP)
│   ├── Windows Client: 10.0.1.x (Public IP)
│   └── Linux Client: 10.0.1.x (Public IP)
├── Competitor 02 Subnet: 10.0.2.0/24
│   └── ...
└── Competitor 10 Subnet: 10.0.10.0/24
    └── ...
```

## Security Configuration

### Windows Instances
- RDP (3389) from `allowed_cidr`
- Full connectivity within subnet
- No outbound internet (air-gapped)

### Ubuntu Instances
- SSH (22) from `allowed_cidr`
- Ports 2222, 80, 443 from `allowed_cidr`
- Full connectivity within subnet
- No outbound internet (air-gapped)

## Default Credentials

All environments use the same credentials (configurable):

- **Windows Administrator**: Set in `windows_admin_password` variable
- **Ubuntu user**: `P@ssw0rd`
- **AD Domain**: `securecorp.local`
- **AD Safe Mode Password**: `P@ssw0rd`

## Competitor Tasks

Participants need to:
1. Access their assigned Windows and Linux machines
2. Join Windows Client to the AD domain (securecorp.local)
3. Join Linux Client to the AD domain
4. Perform security hardening tasks

## Resource Costs

Default instance types (per competitor):
- 1x t3.medium (DC): ~$0.0416/hour
- 2x t3.small (Clients): ~$0.0208/hour each

Total per hour (10 competitors): ~$0.832/hour (~$20/day)

## Cleanup

```bash
# Destroy all resources
terraform destroy
```

## Module Structure

```
cyber-competition-infra/
├── modules/
│   ├── network/      # VPC, subnets, routing
│   ├── security/     # Security groups
│   └── compute/      # EC2 instances
├── main.tf           # Root module
├── variables.tf      # Input variables
├── outputs.tf        # Output generation
└── terraform.tfvars  # Your configuration
```

## Troubleshooting

### DC Promotion Fails
- Check user_data logs: `C:\ProgramData\Amazon\EC2-Windows\Launch\Log\UserdataExecution.log`
- Verify AD DS role is installed in snapshot
- Ensure sufficient instance resources (t3.medium minimum)

### RDP Connection Issues
- Verify `allowed_cidr` includes your IP
- Check security groups in AWS Console
- Confirm instance has public IP

### Password Not Working
- Verify you're using the password set in your snapshot
- Check `windows_admin_password` variable matches snapshot
- For Ubuntu, ensure SSH password auth is enabled in AMI

## Customization

### Change Number of Competitors
Edit `num_competitors` in terraform.tfvars (1-10)

### Adjust Instance Sizes
```hcl
dc_instance_type           = "t3.large"
win_client_instance_type   = "t3.medium"
linux_client_instance_type = "t3.medium"
```

### Modify Network Range
```hcl
vpc_cidr = "192.168.0.0/16"
```

## Support

For issues or questions, check Terraform output for error messages and AWS CloudWatch logs.
