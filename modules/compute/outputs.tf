output "dc_instance_ids" {
  description = "List of DC instance IDs"
  value       = aws_instance.dc[*].id
}

output "dc_public_ips" {
  description = "List of DC public IPs"
  value       = aws_instance.dc[*].public_ip
}

output "win_client_instance_ids" {
  description = "List of Windows client instance IDs"
  value       = aws_instance.win_client[*].id
}

output "win_client_public_ips" {
  description = "List of Windows client public IPs"
  value       = aws_instance.win_client[*].public_ip
}

output "linux_client_instance_ids" {
  description = "List of Linux client instance IDs"
  value       = aws_instance.linux_client[*].id
}

output "linux_client_public_ips" {
  description = "List of Linux client public IPs"
  value       = aws_instance.linux_client[*].public_ip
}
