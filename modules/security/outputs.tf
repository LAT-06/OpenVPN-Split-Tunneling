output "vpn_server_sg_id" {
  description = "The ID of the VPN server security group"
  value       = aws_security_group.vpn_server.id
}

output "test_target_sg_id" {
  description = "The ID of the test target security group"
  value       = aws_security_group.test_target.id
}
