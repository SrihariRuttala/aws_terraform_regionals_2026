# Project Summary - Cyber Competition Infrastructure

## Overview

This Terraform project creates isolated Active Directory environments for cybersecurity competition participants. Each competitor receives a complete Windows domain environment with Linux integration capabilities.

## What Gets Deployed

### Per Competitor (x10 by default)
- **1 Windows Server 2022 Domain Controller**
  - Pre-configured domain: `securecorp.local`
  - DNS server configured
  - Ready for client joins
  
- **1 Windows Server 2022 Client**
  - Not domain-joined (competitor task)
  - Ready for hardening exercises
  
- **1 Ubuntu 24.04 Client**
  - AD tools pre-installed (realmd, sssd, adcli)
  - Not domain-joined (competitor task)
  - SSH password authentication enabled

### Network Infrastructure
- **1 VPC** (`10.0.0.0/16`)
- **10 Subnets** (`10.0.1.0/24` through `10.0.10.0/24`)
- **1 Internet Gateway** (inbound only)
- **Complete isolation** between competitors
- **Air-gapped** environments (no outbound internet)

### Security Configuration
- RDP access (port 3389) from specified CIDR
- SSH access (port 22) from specified CIDR
- Additional Ubuntu ports: 2222, 80, 443
- Full communication within each subnet
- Zero outbound internet access

## Key Features

### ✅ Modular Design
- Separate modules for network, security, and compute
- Easy to customize and extend
- Clean separation of concerns

### ✅ Automated Provisioning
- DC automatically promoted via user_data
- No manual intervention required
- Consistent deployments

### ✅ Credential Management
- Automatic generation of credential files
- Three formats: Markdown, JSON, CSV
- Easy distribution to competitors

### ✅ Cost Optimized
- Configurable instance sizes
- Easy to scale up/down
- Can be stopped when not in use

### ✅ Air-Gapped Security
- No outbound internet access
- Isolated environments per competitor
- Controlled inbound access only

## File Structure

```
cyber-competition-infra/
├── modules/
│   ├── network/              # VPC, subnets, routing
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   ├── security/             # Security groups
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   └── compute/              # EC2 instances
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
├── outputs/                  # Generated credentials
│   ├── competitors.md        # Markdown table
│   ├── competitors.json      # JSON format
│   └── competitors.csv       # CSV format
├── main.tf                   # Root module orchestration
├── variables.tf              # Input variable definitions
├── outputs.tf                # Output generation logic
├── terraform.tfvars.example  # Example configuration
├── .gitignore               # Git exclusions
├── README.md                # Quick start guide
├── DEPLOYMENT_GUIDE.md      # Detailed deployment steps
├── validate.sh              # Validation script
└── PROJECT_SUMMARY.md       # This file
```

## Prerequisites

### AWS Resources Needed
1. AWS Account with EC2 permissions
2. Key pair created in target region
3. Three AMI snapshots:
   - Windows 2022 + AD DS role
   - Windows 2022 clean
   - Ubuntu 24.04 + AD tools

### Tools Required
- Terraform >= 1.0
- AWS CLI (configured)
- jq (for validation script)
- SSH client
- RDP client

## Configuration Variables

### Required
```hcl
allowed_cidr           # Your IP/competition venue IP
dc_ami                 # Windows 2022 DC AMI ID
win_client_ami         # Windows 2022 client AMI ID
linux_client_ami       # Ubuntu 24.04 AMI ID
key_pair_name          # AWS key pair name
windows_admin_password # Administrator password from AMIs
```

### Optional (with defaults)
```hcl
num_competitors        = 10
aws_region            = "us-east-1"
vpc_cidr              = "10.0.0.0/16"
dc_instance_type      = "t3.medium"
win_client_instance_type = "t3.small"
linux_client_instance_type = "t3.small"
```

## Deployment Workflow

```mermaid
graph TD
    A[Prepare AMI Snapshots] --> B[Configure terraform.tfvars]
    B --> C[terraform init]
    C --> D[terraform plan]
    D --> E[terraform apply]
    E --> F[Wait 10-15 min for DC promotion]
    F --> G[Run validate.sh]
    G --> H[Distribute credentials]
    H --> I[Competition Day!]
    I --> J[terraform destroy]
```

## Output Files

### Markdown Table (competitors.md)
Human-readable table format with all credentials and IPs. Great for printing or quick reference.

### JSON (competitors.json)
Structured data format for programmatic access. Use with jq for automation.

### CSV (competitors.csv)
Spreadsheet-compatible format. Import into Excel/Google Sheets for management.

## Security Considerations

### ✅ Good Security Practices
- No default outbound internet (air-gapped)
- Isolated subnets per competitor
- Restricted inbound access via CIDR
- Separate credentials per environment

### ⚠️ Important Notes
- Same Windows password across all DCs (for convenience)
- Same Ubuntu password across all clients (for convenience)
- Public IPs exposed to specified CIDR
- RDP/SSH password authentication (not key-based for Windows)

### 🔒 For Production/Real Use
Consider:
- Unique passwords per competitor
- MFA for administrative access
- VPN instead of direct RDP/SSH
- Network ACLs for additional security
- AWS Session Manager instead of SSH

## Cost Analysis

### Hourly Costs (us-east-1 prices)
- t3.medium (DC): $0.0416/hr
- t3.small (Client): $0.0208/hr × 2

**Per competitor:** ~$0.0832/hr
**10 competitors:** ~$0.832/hr (~$20/day, ~$600/month)

### Cost Saving Tips
1. Use spot instances (60-70% savings)
2. Stop instances when not in use
3. Use smaller instance types for testing
4. Deploy only needed number of competitors
5. Destroy infrastructure promptly after competition

## Customization Examples

### Fewer Competitors
```hcl
num_competitors = 5
```

### Different Region
```hcl
aws_region = "ap-south-1"  # Mumbai
```

### Larger Instances
```hcl
dc_instance_type = "t3.large"
win_client_instance_type = "t3.medium"
```

### Different Network Range
```hcl
vpc_cidr = "192.168.0.0/16"
```

## Troubleshooting Quick Reference

| Issue | Check | Solution |
|-------|-------|----------|
| Can't RDP | Security group | Verify `allowed_cidr` includes your IP |
| DC promotion failed | User data logs | Check `UserdataExecution.log` on DC |
| DNS not working | DC status | Wait 10-15 min, restart DNS service |
| Wrong password | Variable mismatch | Verify `windows_admin_password` matches AMI |
| SSH failed | SSH config | Verify password auth enabled in AMI |
| Can't join domain | Network/DNS | Check intra-subnet SG, DC DNS service |

## Validation Checklist

After `terraform apply`:

- [ ] All instances running (AWS Console)
- [ ] All public IPs assigned
- [ ] Can RDP to DC
- [ ] Can RDP to Windows client
- [ ] Can SSH to Linux client
- [ ] DC shows as domain controller (ADUC)
- [ ] DNS resolves securecorp.local
- [ ] Can join Windows client to domain
- [ ] Can join Linux client to domain
- [ ] Credentials files generated in outputs/

## Support and Maintenance

### Getting Help
1. Check `terraform.log` for Terraform errors
2. Check AWS CloudWatch for instance logs
3. Check userdata execution logs on Windows
4. Run `validate.sh` for connectivity tests

### Updating Infrastructure
```bash
# Modify terraform.tfvars
# Then apply changes
terraform apply

# Terraform will show what will change
# Review carefully before confirming
```

### Backup Strategy
```bash
# Export current state
terraform show -json > backup-$(date +%Y%m%d).json

# Backup credentials
cp -r outputs/ outputs-backup-$(date +%Y%m%d)/
```

## Competition Day Checklist

### T-7 Days
- [ ] Create and test AMI snapshots
- [ ] Deploy test environment (1-2 competitors)
- [ ] Verify DC promotion works
- [ ] Test domain joins

### T-3 Days
- [ ] Deploy full environment (all competitors)
- [ ] Validate all instances accessible
- [ ] Test one complete workflow end-to-end
- [ ] Generate and review credential files

### T-1 Day
- [ ] Final validation of all systems
- [ ] Print/prepare credential distribution
- [ ] Brief technical support team
- [ ] Have rollback plan ready

### Competition Day
- [ ] Verify all systems up before start
- [ ] Distribute credentials to competitors
- [ ] Monitor for issues
- [ ] Provide technical support as needed

### T+1 Day
- [ ] Collect any needed logs/data
- [ ] Run `terraform destroy`
- [ ] Verify all resources cleaned up
- [ ] Document lessons learned

## License and Credits

This infrastructure code is provided as-is for cybersecurity competition use.

### Technologies Used
- Terraform (Infrastructure as Code)
- AWS EC2 (Compute)
- Windows Server 2022 (AD Domain Services)
- Ubuntu 24.04 (Linux client)

### Best Practices Followed
- Modular design
- Infrastructure as Code
- Automated provisioning
- Documentation-first approach
- Security by default

## Future Enhancements

Potential improvements:
- [ ] Add monitoring/alerting
- [ ] Integrate with AWS Session Manager
- [ ] Add automated testing suite
- [ ] Support for multiple regions
- [ ] Auto-scaling capabilities
- [ ] Cost reporting dashboard
- [ ] Backup/restore functionality
- [ ] CI/CD integration
