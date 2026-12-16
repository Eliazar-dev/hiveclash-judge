#!/usr/bin/env bash
# Downloads Judge0 CE v1.13.1 (official release) and prepares passwords.
# Run on a SEPARATE Ubuntu 22.04 server that already has Docker + docker-compose.
set -euo pipefail
VER=v1.13.1
[ -f judge0-$VER.zip ] || wget https://github.com/judge0/judge0/releases/download/$VER/judge0-$VER.zip
[ -d judge0-$VER ] || unzip -q judge0-$VER.zip
cd judge0-$VER
rnd() { head -c 48 /dev/urandom | base64 | tr -dc 'A-Za-z0-9' | head -c 32; }
sed -i "s/^REDIS_PASSWORD=.*/REDIS_PASSWORD=$(rnd)/" judge0.conf
sed -i "s/^POSTGRES_PASSWORD=.*/POSTGRES_PASSWORD=$(rnd)/" judge0.conf
TOKEN=$(rnd)
sed -i "s/^AUTHN_TOKEN=.*/AUTHN_TOKEN=$TOKEN/" judge0.conf
echo
echo "Passwords written to judge0-$VER/judge0.conf"
echo "Your backend settings:"
echo "  JUDGE0_URL=http://<this-server-ip>:2358"
echo "  JUDGE0_AUTH_TOKEN=$TOKEN"
echo
echo "Next:"
echo "  cd judge0-$VER && docker-compose up -d db redis && sleep 10 && docker-compose up -d && sleep 5"
echo "  Then open http://<this-server-ip>:2358/docs and test GET /languages"
