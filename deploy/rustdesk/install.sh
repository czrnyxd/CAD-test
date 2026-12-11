#!/usr/bin/env bash
# Runs ON THE VPS (started by deploy/deploy-rustdesk.ps1). Installs/updates the RustDesk server in
# /opt/rustdesk. The key pair in /opt/rustdesk/data is created once and never overwritten.
set -euo pipefail

BASE="${RUSTDESK_BASE:-/opt/rustdesk}"
command -v docker >/dev/null || { echo "Brak Dockera na serwerze"; exit 1; }

mkdir -p "$BASE/data"
mv /tmp/rustdesk-compose.yml "$BASE/docker-compose.yml"

# Ports used by Friendcord / BusBar CAD are different, but check nothing else holds ours.
for p in 21115 21116 21117; do
  if ss -ltnH "sport = :$p" | grep -q . && ! docker ps --format '{{.Names}}' | grep -q '^rustdesk-'; then
    echo "!!! Port $p jest zajety przez inny program:"; ss -ltnp "sport = :$p"; exit 1
  fi
done

cd "$BASE"
echo ">>> Pobieranie i uruchamianie serwera RustDesk..."
docker compose -p rustdesk pull
docker compose -p rustdesk up -d

if command -v ufw >/dev/null && ufw status | grep -q 'Status: active'; then
  echo ">>> Otwieram porty w zaporze ufw..."
  ufw allow 21115:21117/tcp comment 'RustDesk' >/dev/null
  ufw allow 21116/udp comment 'RustDesk' >/dev/null
fi

for _ in $(seq 1 30); do
  [ -s "$BASE/data/id_ed25519.pub" ] && break
  sleep 1
done
[ -s "$BASE/data/id_ed25519.pub" ] || { echo "!!! Brak klucza. Logi: docker logs rustdesk-hbbs"; exit 1; }

IP="${1:-$(hostname -I | awk '{print $1}')}"
echo ""
echo ">>> Serwer RustDesk dziala."
echo ">>> W RustDesku na kazdym urzadzeniu: Ustawienia -> Siec -> Serwer ID/przekaznika"
echo ">>>   Serwer ID:         $IP"
echo ">>>   Serwer przekaznika: $IP"
echo ">>>   Klucz:             $(cat "$BASE/data/id_ed25519.pub")"
