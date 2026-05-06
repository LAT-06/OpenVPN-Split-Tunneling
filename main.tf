resource "tls_private_key" "main" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "generated_key" {
  key_name   = "vpn-split-tunnel-key"
  public_key = tls_private_key.main.public_key_openssh
}

resource "local_file" "private_key" {
  content         = tls_private_key.main.private_key_pem
  filename        = "id_rsa.pem"
  file_permission = "0600"
}

module "network" {
  source = "./modules/network"

  aws_region          = var.aws_region
  vpc_cidr            = var.vpc_cidr
  public_subnet_cidr  = var.public_subnet_cidr
  private_subnet_cidr = var.private_subnet_cidr
}

module "security" {
  source = "./modules/security"

  vpc_id   = module.network.vpc_id
  vpc_cidr = var.vpc_cidr
  my_ip    = var.my_ip
}

module "vpn_server" {
  source = "./modules/vpn_server"

  instance_type     = var.instance_type
  subnet_id         = module.network.public_subnet_id
  security_group_id = module.security.vpn_server_sg_id
  key_name          = aws_key_pair.generated_key.key_name
}

module "test_target" {
  source = "./modules/test_target"

  instance_type     = var.instance_type
  subnet_id         = module.network.private_subnet_id
  security_group_id = module.security.test_target_sg_id
  key_name          = aws_key_pair.generated_key.key_name
}

module "test_client" {
  source = "./modules/test_client"

  instance_type     = var.instance_type
  subnet_id         = module.network.public_subnet_id
  security_group_id = module.security.vpn_server_sg_id # Reuse VPN SG for SSH/Outbound
  key_name          = aws_key_pair.generated_key.key_name
  vpn_server_ip     = module.vpn_server.public_ip
  target_ip         = module.test_target.private_ip
  private_key       = tls_private_key.main.private_key_pem
}
