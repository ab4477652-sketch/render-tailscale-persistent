#!/bin/bash
set -eu

PORT="${PORT:-10000}"
mkdir -p /root/persist /var/run/sshd ~/.config/rclone

echo "root:${ROOT_PASSWORD:-changeme123}" | chpasswd

cat > ~/.config/rclone/rclone.conf <<EOF
[persist]
type = s3
provider = Other
access_key_id = ${S3_ACCESS_KEY}
secret_access_key = ${S3_SECRET_KEY}
endpoint = https://s3.filebase.com
EOF

# Bind Render's required web port immediately so the service is detected.
python3 -m http.server "$PORT" --bind 0.0.0.0 &
WEB_PID=$!

echo "Attempting to restore persistent files..."
rclone copy "persist:${S3_BUCKET}" /root/persist --create-empty-src-dirs || echo "Storage restore failed; continuing."

(crontab -l 2>/dev/null || true; echo "*/5 * * * * rclone copy /root/persist persist:${S3_BUCKET} >/tmp/rclone-backup.log 2>&1") | crontab -
service cron start || true
service ssh start || true

tailscaled --tun=userspace-networking --socks5-server=localhost:1055 --outbound-http-proxy-listen=localhost:1055 &
sleep 3
tailscale up --authkey="${TS_AUTHKEY}" --hostname="render-ubuntu" --ssh

echo "Tailscale connected. SSH via: ssh root@render-ubuntu"
wait "$WEB_PID"
