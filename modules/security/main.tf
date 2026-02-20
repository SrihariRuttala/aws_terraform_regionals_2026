# Windows Security Group
resource "aws_security_group" "windows" {
  name        = "windows-sg"
  description = "Security group for Windows instances (DC and Client)"
  vpc_id      = var.vpc_id

  # RDP access from allowed CIDR
  ingress {
    description = "RDP from allowed CIDR"
    from_port   = 3389
    to_port     = 3389
    protocol    = "tcp"
    cidr_blocks = [var.allowed_cidr]
  }

  # No outbound internet (air-gapped)
  egress {
    description = "No outbound internet"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = []
  }
}

# Ubuntu Security Group
resource "aws_security_group" "ubuntu" {
  name        = "ubuntu-sg"
  description = "Security group for Ubuntu instances"
  vpc_id      = var.vpc_id

  # SSH and services (22, 2222, 80, 443) from allowed CIDR
  ingress {
    description = "SSH from allowed CIDR"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.allowed_cidr]
  }

  ingress {
    description = "Port 2222 from allowed CIDR"
    from_port   = 2222
    to_port     = 2222
    protocol    = "tcp"
    cidr_blocks = [var.allowed_cidr]
  }

  ingress {
    description = "HTTP from allowed CIDR"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = [var.allowed_cidr]
  }

  ingress {
    description = "HTTPS from allowed CIDR"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [var.allowed_cidr]
  }

  # No outbound internet (air-gapped)
  egress {
    description = "No outbound internet"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = []
  }
}

# Intra-subnet Security Groups - one per competitor
resource "aws_security_group" "intra_subnet" {
  count       = var.num_competitors
  name        = "intra-subnet-sg-${format("%02d", count.index + 1)}"
  description = "Allow all traffic within competitor ${format("%02d", count.index + 1)} subnet"
  vpc_id      = var.vpc_id

  # Allow all inbound from same subnet
  ingress {
    description = "All traffic from subnet"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = [var.subnet_cidrs[count.index]]
  }

  # Allow all outbound to same subnet
  egress {
    description = "All traffic to subnet"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = [var.subnet_cidrs[count.index]]
  }
}
