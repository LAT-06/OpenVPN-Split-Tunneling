output "private_ip" {
  description = "Private IP of the test target"
  value       = aws_instance.test_target.private_ip
}
