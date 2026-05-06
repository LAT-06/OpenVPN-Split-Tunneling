output "public_ip" {
  description = "Public IP of the VPN server"
  value       = aws_instance.vpn.public_ip
}

output "instance_id" {
  description = "Instance ID of the VPN server"
  value       = aws_instance.vpn.id
}
