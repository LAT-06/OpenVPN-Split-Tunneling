#!/bin/bash
set -e

# Log output to user_data.log for debugging
exec > >(tee /var/log/user_data.log|logger -t user-data -s 2>/dev/console) 2>&1

echo "Starting Manual OpenVPN Installation..."

# Install OpenVPN and Easy-RSA
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y openvpn easy-rsa curl iptables-persistent

# Setup Easy-RSA
make-cadir /etc/openvpn/easy-rsa
cd /etc/openvpn/easy-rsa

# Initialize PKI and Build CA (No Passphrase)
./easyrsa init-pki
./easyrsa --batch build-ca nopass
./easyrsa --batch gen-req server nopass
./easyrsa --batch sign-req server server
./easyrsa --batch gen-dh
openvpn --genkey secret /etc/openvpn/ta.key

# Generate Client Cert
./easyrsa --batch gen-req client1 nopass
./easyrsa --batch sign-req client client1

# Copy files to OpenVPN dir
cp pki/ca.crt pki/private/server.key pki/issued/server.crt pki/dh.pem /etc/openvpn/

# Create Server Config
cat <<EOF > /etc/openvpn/server.conf
port 1194
proto udp
dev tun
ca ca.crt
cert server.crt
key server.key
dh dh.pem
auth SHA512
tls-auth ta.key 0
topology subnet
server 10.8.0.0 255.255.255.0
ifconfig-pool-persist ipp.txt
push "route 10.0.0.0 255.255.0.0"
keepalive 10 120
cipher AES-256-CBC
user nobody
group nogroup
persist-key
persist-tun
status openvpn-status.log
verb 3
EOF

# Enable Forwarding
sysctl -w net.ipv4.ip_forward=1
echo "net.ipv4.ip_forward=1" >> /etc/sysctl.conf

# IPTables NAT
iptables -t nat -A POSTROUTING -s 10.8.0.0/24 -o eth0 -j MASQUERADE
netfilter-persistent save

# Start Service
systemctl enable openvpn@server
systemctl start openvpn@server

# Generate Client Profile (.ovpn)
CA=$(cat /etc/openvpn/ca.crt)
CERT=$(cat /etc/openvpn/easy-rsa/pki/issued/client1.crt | sed -ne '/-BEGIN CERTIFICATE-/,/-END CERTIFICATE-/p')
KEY=$(cat /etc/openvpn/easy-rsa/pki/private/client1.key)
TLS_AUTH=$(cat /etc/openvpn/ta.key)
PUBLIC_IP=$(curl -s http://169.254.169.254/latest/meta-data/public-ipv4)

cat <<EOF > /root/client1.ovpn
client
dev tun
proto udp
remote $PUBLIC_IP 1194
resolv-retry infinite
nobind
persist-key
persist-tun
remote-cert-tls server
auth SHA512
cipher AES-256-CBC
ignore-unknown-option block-outside-dns
verb 3
<ca>
$CA
</ca>
<cert>
$CERT
</cert>
<key>
$KEY
</key>
<tls-auth>
$TLS_AUTH
</tls-auth>
key-direction 1
EOF

echo "Installation complete. /root/client1.ovpn is ready."
