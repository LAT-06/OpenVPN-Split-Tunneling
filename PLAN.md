# OpenVPN Split-Tunneling Sandbox Plan (Automated Key Generation)

## 1. Architecture Overview
- **Access Method:** SSH via a Terraform-generated Key Pair.
- **Security:** Public IP restriction for SSH is optional (defaults to 0.0.0.0/0 if not provided).

## 2. Modular Terraform Design
### Root Module
- `tls_private_key`: Generates a new RSA private key.
- `aws_key_pair`: Registers the public key with AWS.
- `local_file`: Saves the private key to `id_rsa.pem` locally for your use.

### Sub-Modules
1.  **`network`**: VPC, Subnets, Routing.
2.  **`security`**: 
    - `vpn_sg`: Port 1194 (UDP) for VPN. Port 22 (SSH) restricted to `my_ip` or open.
3.  **`vpn_server`**: Ubuntu 24.04 using the generated key.
4.  **`test_target`**: Private EC2 using the generated key.

## 3. VPN Server Implementation Details
- `user_data.sh` handles the OpenVPN installation and Split-Tunnel config.

## 4. Verification Strategy
- **Access:** `ssh -i id_rsa.pem ubuntu@<public-ip>`
- **Split Tunnel:** Verify local traffic stays local, VPC traffic goes via tunnel.
