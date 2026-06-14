output "devops_server_public_ip" {
  description = "Public IP of the DevOps / K8s bootstrap server"
  value       = aws_eip.devops.public_ip
}

output "devops_server_id" {
  description = "EC2 instance ID"
  value       = aws_instance.devops_server.id
}

output "security_group_id" {
  description = "Security group attached to the DevOps server"
  value       = aws_security_group.devops_server.id
}
