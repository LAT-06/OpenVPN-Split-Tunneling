data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
}

resource "aws_instance" "test_client" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  subnet_id                   = var.subnet_id
  vpc_security_group_ids      = [var.security_group_id]
  key_name                    = var.key_name
  associate_public_ip_address = true

  # We use user_data to simulate a real user connecting
  user_data = templatefile("${path.root}/scripts/test_client_setup.tftpl", {
    vpn_server_ip = var.vpn_server_ip
    target_ip     = var.target_ip
    private_key   = var.private_key
  })

  tags = {
    Name = "vpn-test-client"
  }
}
