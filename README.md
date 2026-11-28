# Render Ubuntu + Tailscale SSH + Filebase persistence

A Docker-based Ubuntu 24.04 service intended to run on Render. It starts SSH, joins Tailscale using an auth key, restores `/root/persist` from a Filebase S3 bucket, and schedules a sync back to the bucket every five minutes.

## Files
- `Dockerfile` — builds the container and installs SSH, Tailscale, rclone, cron and Python.
- `start.sh` — configures persistence, starts services and joins Tailscale.

## Deploy on Render
1. Create a **Web Service** on Render and connect this repository.
2. Select **Docker**.
3. Set the environment variables below in Render's Environment settings.
4. Deploy and inspect logs for Tailscale connection status.

## Environment variables
| Variable | Purpose |
|---|---|
| `ROOT_PASSWORD` | Root password set at startup. Use a strong unique value. |
| `S3_ACCESS_KEY` | Filebase S3 access key. |
| `S3_SECRET_KEY` | Filebase S3 secret key. |
| `S3_BUCKET` | Filebase bucket name. |
| `TS_AUTHKEY` | Tailscale authentication key. |

## Connect
Once connected and permitted by your tailnet policies:
```bash
ssh root@render-ubuntu
```

## Persistent data
Startup restores `persist:${S3_BUCKET}` to `/root/persist`. Cron schedules a sync from `/root/persist` back to the bucket every five minutes.

## Security and reliability notes
- The script defaults to `changeme123` if `ROOT_PASSWORD` is unset. **Never deploy with that default.**
- Keep credentials out of source control; set them only in Render environment settings.
- `rclone sync` can delete destination files that aren't present at the source. Review sync direction and backup contents carefully.
- Restore errors are ignored (`|| true`); verify backups independently.
- Confirm `https://filebase.com` is the correct S3 endpoint for your Filebase configuration.
- This uses Tailscale userspace networking and is a starter configuration, not a hardened production server.

## License
No license is provided by default. Add one if you want to grant reuse or distribution rights.