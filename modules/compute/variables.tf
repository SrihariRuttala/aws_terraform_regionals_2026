variable "num_competitors" {
  description = "Number of competitors"
  type        = number
}

variable "subnet_ids" {
  description = "List of subnet IDs"
  type        = list(string)
}

variable "windows_sg_id" {
  description = "Security group ID for Windows instances"
  type        = string
}

variable "ubuntu_sg_id" {
  description = "Security group ID for Ubuntu instances"
  type        = string
}

variable "intra_subnet_sg_ids" {
  description = "List of intra-subnet security group IDs"
  type        = list(string)
}

variable "dc_ami" {
  description = "AMI ID for Domain Controller"
  type        = string
}

variable "win_client_ami" {
  description = "AMI ID for Windows client"
  type        = string
}

variable "linux_client_ami" {
  description = "AMI ID for Linux client"
  type        = string
}

variable "dc_instance_type" {
  description = "Instance type for Domain Controller"
  type        = string
}

variable "win_client_instance_type" {
  description = "Instance type for Windows client"
  type        = string
}

variable "linux_client_instance_type" {
  description = "Instance type for Linux client"
  type        = string
}

variable "key_pair_name" {
  description = "AWS key pair name"
  type        = string
}
