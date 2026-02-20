variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "allowed_cidr" {
  description = "CIDR block allowed for RDP/SSH access"
  type        = string
}

variable "num_competitors" {
  description = "Number of competitors"
  type        = number
}

variable "subnet_cidrs" {
  description = "List of subnet CIDR blocks"
  type        = list(string)
}
