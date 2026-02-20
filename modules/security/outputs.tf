output "windows_sg_id" {
  description = "Security group ID for Windows instances"
  value       = aws_security_group.windows.id
}

output "ubuntu_sg_id" {
  description = "Security group ID for Ubuntu instances"
  value       = aws_security_group.ubuntu.id
}

output "intra_subnet_sg_ids" {
  description = "List of intra-subnet security group IDs"
  value       = aws_security_group.intra_subnet[*].id
}
