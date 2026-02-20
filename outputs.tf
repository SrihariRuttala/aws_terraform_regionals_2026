# Local values for credentials
locals {
  ubuntu_password          = "P@ssw0rd"
  ad_domain                = "securecorp.local"
  ad_safe_mode_password    = "P@ssw0rd"

  # Build competitor data structure
  competitors = [
    for i in range(var.num_competitors) : {
      id                      = format("%02d", i + 1)
      subnet_cidr             = module.network.subnet_cidrs[i]
      dc_public_ip            = module.compute.dc_public_ips[i]
      win_client_public_ip    = module.compute.win_client_public_ips[i]
      linux_client_public_ip  = module.compute.linux_client_public_ips[i]
      windows_admin_password  = var.windows_admin_password
      ubuntu_password         = local.ubuntu_password
      ad_domain               = local.ad_domain
      ad_safe_mode_password   = local.ad_safe_mode_password
    }
  ]
}

# Output competitor data as JSON
output "competitors_json" {
  description = "All competitor information in JSON format"
  value = jsonencode({
    competitors = local.competitors
  })
  sensitive=true
}

# Generate Markdown table
resource "local_file" "competitors_md" {
  filename = "${path.module}/outputs/competitors.md"
  content  = <<-EOT
# Cyber Competition - Competitor Credentials

| Competitor | Subnet CIDR   | DC IP           | Win Client IP   | Linux Client IP | Win Admin Pass | Ubuntu Pass | AD Domain        | AD Safe Mode |
|------------|---------------|-----------------|-----------------|-----------------|----------------|-------------|------------------|--------------|
%{for comp in local.competitors~}
| ${comp.id}         | ${comp.subnet_cidr} | ${comp.dc_public_ip} | ${comp.win_client_public_ip} | ${comp.linux_client_public_ip} | ${comp.windows_admin_password} | ${comp.ubuntu_password} | ${comp.ad_domain} | ${comp.ad_safe_mode_password} |
%{endfor~}

## Access Instructions

### Windows Machines (DC and Client)
- Protocol: RDP
- Port: 3389
- Username: Administrator
- Password: See table above

### Linux Machine
- Protocol: SSH
- Port: 22
- Username: ubuntu
- Password: See table above

### Additional Ports (Ubuntu)
- Port 2222, 80, 443 also accessible

## Notes
- All environments are isolated (separate subnets)
- AD Domain is pre-configured on DC: securecorp.local
- Competitors need to join Windows and Linux clients to the domain
- No outbound internet access (air-gapped environment)
EOT
}

# Generate JSON file
resource "local_file" "competitors_json" {
  filename = "${path.module}/outputs/competitors.json"
  content = jsonencode({
    competitors = local.competitors
  })
}

# Generate CSV file
resource "local_file" "competitors_csv" {
  filename = "${path.module}/outputs/competitors.csv"
  content  = <<-EOT
Competitor,Subnet CIDR,DC IP,Win Client IP,Linux Client IP,Win Admin Pass,Ubuntu Pass,AD Domain,AD Safe Mode
%{for comp in local.competitors~}
${comp.id},${comp.subnet_cidr},${comp.dc_public_ip},${comp.win_client_public_ip},${comp.linux_client_public_ip},${comp.windows_admin_password},${comp.ubuntu_password},${comp.ad_domain},${comp.ad_safe_mode_password}
%{endfor~}
EOT
}

# Output file paths
output "output_files" {
  description = "Paths to generated credential files"
  value = {
    markdown = local_file.competitors_md.filename
    json     = local_file.competitors_json.filename
    csv      = local_file.competitors_csv.filename
  }
}

# Summary output
output "deployment_summary" {
  description = "Deployment summary"
  value = {
    total_competitors    = var.num_competitors
    total_instances      = var.num_competitors * 3
    vpc_cidr             = var.vpc_cidr
    region               = var.aws_region
  }
}
