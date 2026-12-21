#!/bin/sh
# Creates .env with random local passwords. Never overwrites an existing file.
set -eu
cd "$(dirname "$0")/.."
if [ -f .env ]; then
  echo ".env already exists; leaving it unchanged."
  exit 0
fi
rand() { openssl rand -hex 24; }
umask 077
cat > .env <<ENV
# Local development secrets, generated $(date -u +%Y-%m-%d). Never commit this file.
POSTGRES_PASSWORD=$(rand)
SHOP_API_DB_PASSWORD=$(rand)
REDIS_PASSWORD=$(rand)
ENV
echo "Wrote .env (readable by you only)."
