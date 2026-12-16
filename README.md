# Contest judge (Judge0 CE)

Runs contestants' code in a sandbox. It must live on its **own small server**, not on Vercel and not on the Django host.

## Server
- Ubuntu 22.04, 2 vCPU / 4 GB RAM is enough for ~50 users (4 vCPU / 8 GB is comfortable).
- Docker and docker-compose installed.
- Judge0 v1.13.1 needs **cgroup v1**: edit `/etc/default/grub`, add `systemd.unified_cgroup_hierarchy=0` to `GRUB_CMDLINE_LINUX`, run `sudo update-grub`, reboot.

## Install
```bash
./setup.sh      # downloads the official release, sets random passwords + auth token
```
Then run the commands it prints. The official docker-compose file comes inside the release zip; we do not ship our own.

## Security
- `setup.sh` sets `AUTHN_TOKEN` so only your backend (sending `X-Auth-Token`) can use it.
- Firewall port 2358 to the backend host's IP only — **only works if the backend has a fixed outbound IP.** Vercel serverless does NOT: there is no stable egress IP to allow-list.
- For a Vercel backend: put Judge0 behind a reverse proxy with a domain + TLS (e.g. Caddy), keep `AUTHN_TOKEN` set, and rely on the token + HTTPS + Judge0's own rate limits. Optionally add IP allow-listing at the proxy if you later move the API to a VPS.
- Tune limits in `judge0.conf` (CPU_TIME_LIMIT, MAX_QUEUE_SIZE, ...). Keep MAX_QUEUE_SIZE above the number of simultaneous submissions you expect.

## Connect to the backend
Set `JUDGE0_URL` and `JUDGE0_AUTH_TOKEN` in the backend `.env`. The language ids in the backend (`default_languages`) are common defaults; confirm them with `GET /languages` on your instance and edit them per contest in the admin.

## Load test before the event
Submit ~50 solutions at once from a script and confirm all finish within a few seconds.
