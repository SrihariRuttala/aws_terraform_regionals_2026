variable "num_competitors" {
  description = "Number of competitors (max 10)"
  type        = number
  default     = 10

  validation {
    condition     = var.num_competitors >= 1 && var.num_competitors <= 10
    error_message = "Number of competitors must be between 1 and 10."
  }
}

variable "allowed_cidr" {
  description = "CIDR block allowed for RDP/SSH/services access (e.g., 0.0.0.0/0 or specific IP)"
  type        = string
}

variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = string
  default     = "10.0.0.0/16"
}

variable "dc_instance_type" {
  description = "Instance type for AD Domain Controller"
  type        = string
  default     = "t3.medium"
}

variable "win_client_instance_type" {
  description = "Instance type for Windows client"
  type        = string
  default     = "t3.small"
}

variable "linux_client_instance_type" {
  description = "Instance type for Linux client"
  type        = string
  default     = "t3.small"
}

variable "dc_ami" {
  description = "AMI ID for Windows Server 2022 with AD DS role installed"
  type        = string
}

variable "win_client_ami" {
  description = "AMI ID for clean Windows Server 2022"
  type        = string
}

variable "linux_client_ami" {
  description = "AMI ID for Ubuntu 24.04 with AD tools (realmd, sssd, adcli)"
  type        = string
}

variable "key_pair_name" {
  description = "AWS key pair name for instance access"
  type        = string
}

variable "aws_region" {
  description = "AWS region for deployment"
  type        = string
  default     = "us-east-1"
}

variable "windows_admin_password" {
  description = "Windows Administrator password from snapshot (for documentation)"
  type        = string
  sensitive   = true
}
