#!/usr/bin/env bash
# Trien khai VIMARU News len VPS Ubuntu 22.04/24.04 (Muc 5).
# Cach dung (tren VPS, voi user co sudo):
#   curl -fsSL https://raw.githubusercontent.com/ITOnyx/btl_devopps/feature/deploy/deploy/setup-vps.sh -o setup-vps.sh
#   bash setup-vps.sh <ten-mien> [http|https]
#     http  (mac dinh): dung yeu cau de bai - 3 cong cong khai 80 / 4000 / 5000
#     https           : Caddy reverse proxy + HTTPS tren cong 80/443 (diem cong)
set -euo pipefail

DOMAIN="${1:?Cach dung: bash setup-vps.sh <ten-mien> [http|https]}"
MODE="${2:-http}"
REPO="https://github.com/ITOnyx/btl_devopps.git"
BRANCH="${BRANCH:-feature/deploy}"
APP_DIR="${APP_DIR:-$HOME/vimaru-news}"

echo "==> 1. Cai Docker Engine + Compose plugin"
if ! command -v docker >/dev/null 2>&1; then
  curl -fsSL https://get.docker.com | sudo sh
  sudo usermod -aG docker "$USER"
fi
DOCKER="docker"; docker info >/dev/null 2>&1 || DOCKER="sudo docker"

echo "==> 2. Mo tuong lua (ufw)"
if command -v ufw >/dev/null 2>&1; then
  sudo ufw allow OpenSSH >/dev/null
  if [ "$MODE" = "https" ]; then
    sudo ufw allow 80/tcp >/dev/null; sudo ufw allow 443/tcp >/dev/null
  else
    sudo ufw allow 80/tcp >/dev/null; sudo ufw allow 4000/tcp >/dev/null; sudo ufw allow 5000/tcp >/dev/null
  fi
  sudo ufw --force enable >/dev/null
  sudo ufw status
fi

echo "==> 3. Lay ma nguon"
if [ -d "$APP_DIR/.git" ]; then
  git -C "$APP_DIR" fetch -q origin && git -C "$APP_DIR" checkout -q "$BRANCH" && git -C "$APP_DIR" pull -q --ff-only
else
  git clone -q -b "$BRANCH" "$REPO" "$APP_DIR"
fi
cd "$APP_DIR"

echo "==> 4. Tao .env (giu nguyen neu da co)"
if [ ! -f .env ]; then
  SECRET="$(openssl rand -hex 32)"
  ADMIN_PW="${ADMIN_PASSWORD:-$(openssl rand -base64 12 | tr -d '/+=')}"
  if [ "$MODE" = "https" ]; then
    API="https://$DOMAIN/api"; AUTH="https://$DOMAIN/api"
  else
    API="http://$DOMAIN:4000/api"; AUTH="http://$DOMAIN:5000/api"
  fi
  cat > .env <<ENV
JWT_SECRET=$SECRET
ADMIN_PASSWORD=$ADMIN_PW
JWT_EXPIRES_IN=2h
DOMAIN=$DOMAIN
FRONTEND_PORT=80
BACKEND_PORT=4000
AUTH_PORT=5000
VITE_API_BASE_URL=$API
VITE_AUTH_BASE_URL=$AUTH
ENV
  chmod 600 .env
  echo "    Mat khau quan tri: $ADMIN_PW  (luu lai, cung nam trong $APP_DIR/.env)"
fi

echo "==> 5. Build va chay"
if [ "$MODE" = "https" ]; then
  COMPOSE="$DOCKER compose -f docker-compose.yml -f docker-compose.https.yml"
else
  COMPOSE="$DOCKER compose"
fi
$COMPOSE up -d --build
$COMPOSE ps

echo "==> Xong. Mo trinh duyet:"
if [ "$MODE" = "https" ]; then echo "    https://$DOMAIN"; else echo "    http://$DOMAIN  (API: http://$DOMAIN:4000/api/news)"; fi
