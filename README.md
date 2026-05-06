# OpenVPN Split-Tunneling Sandbox

A professional-grade AWS infrastructure deployed via Terraform to demonstrate and test OpenVPN Split-Tunneling. This setup allows you to access private AWS resources through a secure tunnel while maintaining your regular internet connection through your local ISP.

## Features

- **Modular Terraform:** Clean separation of Network, Security, and Compute resources.
- **Automated PKI:** Manual hardened OpenVPN installation with Easy-RSA certificate management.
- **Split-Tunneling Logic:** Configured to route only VPC traffic (10.0.0.0/16) through the tunnel.
- **Automated Testing:** Includes a dedicated "Test Client" instance that connects to the VPN automatically to verify routing.
- **Security First:** Automated SSH Key generation and hardened Security Groups.

## Architecture

- **VPC:** 10.0.0.0/16
- **VPN Subnet:** 10.8.0.0/24
- **VPN Server:** Ubuntu 24.04 (Public Subnet)
- **Test Target:** Amazon Linux (Private Subnet - No Public IP)
- **Test Client:** Ubuntu 24.04 (Public Subnet - Used for automated verification)

## Prerequisites

- Terraform >= 1.5.0
- AWS CLI configured with appropriate permissions
- OpenVPN Client (e.g., OpenVPN Connect for macOS/Windows)

## Quick Start

1. **Initialize and Deploy:**
   ```bash
   terraform init
   terraform apply -auto-approve
   ```

2. **Retrieve your SSH Key:**
   The private key `id_rsa.pem` is generated in the root directory. Set permissions:
   ```bash
   chmod 600 id_rsa.pem
   ```

3. **Download the VPN Profile:**
   Use the outputted SSH instruction to pull the `.ovpn` file:
   ```bash
   ssh -i id_rsa.pem -o StrictHostKeyChecking=no ubuntu@<VPN_PUBLIC_IP> 'sudo cat /root/client1.ovpn' > client.ovpn
   ```

4. **Connect and Test:**
   - Import `client.ovpn` into your OpenVPN app.
   - Ping the private target: `ping 10.0.2.59` (Success proves tunnel works).
   - Check your IP: `curl ifconfig.me` (Should show your HOME IP, proving Split-Tunnel works).

## Troubleshooting

### IP Address Conflict
If you have multiple clients (e.g., your MacBook and the automated Test Client) connecting simultaneously, they may conflict if using the same certificate. Generate a unique certificate for additional clients:
```bash
sudo -i bash -c "cd /etc/openvpn/easy-rsa && ./easyrsa --batch gen-req new-client-name nopass && ./easyrsa --batch sign-req client new-client-name"
```

### Routing on macOS
If the tunnel connects but you cannot ping the private IP, ensure the `route 10.0.0.0 255.255.0.0` directive is present in your `.ovpn` file.

## Cleanup

To avoid AWS charges, destroy the infrastructure when finished:
```bash
terraform destroy -auto-approve
```
