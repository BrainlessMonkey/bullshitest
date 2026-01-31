#!/bin/sh
set -eu

SSL_DIR="/etc/nginx/ssl"
CRT="$SSL_DIR/server.crt"
KEY="$SSL_DIR/server.key"

mkdir -p "$SSL_DIR"

if [ ! -f "$CRT" ] || [ ! -f "$KEY" ]; then
  echo "[nginx] generating self-signed certificate..."
  openssl req -x509 -newkey rsa:4096 -nodes         -keyout "$KEY" -out "$CRT" -days 365         -subj "/C=CH/ST=VD/L=Lausanne/O=42/OU=Inception/CN=localhost" >/dev/null 2>&1
fi

exec "$@"
