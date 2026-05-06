output "vpn_public_ip" {
  description = "Public IP of the VPN Server"
  value       = module.vpn_server.public_ip
}

output "test_target_private_ip" {
  description = "Private IP of the internal Test Target"
  value       = module.test_target.private_ip
}

output "ssh_instructions" {
  description = "Instructions to retrieve the OVPN file"
  value       = "Run: ssh -i id_rsa.pem ubuntu@${module.vpn_server.public_ip} 'sudo cat /root/client1.ovpn' > client.ovpn"
}

output "test_client_public_ip" {
  description = "Public IP of the automated test client"
  value       = module.test_client.public_ip
}

output "automated_test_instructions" {
  description = "How to see the automated test results"
  value       = "Run: ssh -i id_rsa.pem -o StrictHostKeyChecking=no ubuntu@${module.test_client.public_ip} 'sudo cat /var/log/user_data.log'"
}
