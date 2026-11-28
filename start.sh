#!/bin/bash
set -e

echo "root:${ROOT_PASSWORD:-changeme123}" | chpasswd

mkdir -p ~/.config/rclone
cat <<EOF > ~/.config/rclone/rclone.conf
[persist]
type = s3
provider = Other
access_key_id = ${S3_ACCESS_KEY}
secret_access_key = ${S3_SECRET_KEY}
endpoint = https://filebase.com
EOF

echo "Restoring persistent storage to /root/persist..."
rclone sync persist:${S3_BUCKET} /root/persist || true

(crontab -l 2>/dev/null; echo "*/5 * * * * rclone sync /root/persist persist:${S3_BUCKET}") | crontab -
service cron start
service ssh start

tailscaled --tun=userspace-networking --socks5-server=localhost:1055 --outbound-http-proxy-listen=localhost:1055 &
sleep 3
tailscale up --authkey="${TS_AUTHKEY}" --hostname="render-ubuntu" --ssh

echo "=========================================="
echo "Tailscale Connected! SSH via: ssh root@render-ubuntu"
echo "=========================================="

python3 -m http.server 10000