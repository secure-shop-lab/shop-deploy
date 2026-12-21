#!/bin/sh
# Creates .env with random local secrets, readable by you only.
# Safe to re-run: existing values are never changed; only missing ones are
# added (so a .env from an earlier phase picks up new variables).
set -eu
cd "$(dirname "$0")/.."
umask 077

hex() { openssl rand -hex "$1"; }

# name, then the command that generates its value
secrets='
POSTGRES_PASSWORD hex 24
SHOP_API_DB_PASSWORD hex 24
REDIS_PASSWORD hex 24
PASSWORD_PEPPER hex 32
TOTP_ENC_KEY openssl rand -base64 32
'

if [ ! -f .env ]; then
  echo "# Local development secrets, generated $(date -u +%Y-%m-%d). Never commit this file." > .env
  created=1
else
  created=0
fi

echo "$secrets" | while read -r name gen; do
  [ -n "$name" ] || continue
  if ! grep -q "^${name}=" .env; then
    # shellcheck disable=SC2086 # $gen is a command and its arguments
    echo "${name}=$($gen)" >> .env
    echo "  added ${name}"
  fi
done

chmod 600 .env
if [ "$created" = 1 ]; then
  echo "Wrote .env (readable by you only)."
else
  echo ".env is up to date (existing values unchanged)."
fi
