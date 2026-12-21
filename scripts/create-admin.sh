#!/bin/sh
# Creates an admin account in the local stack. The admin must set up two-step
# verification at first sign-in before any admin endpoint works.
set -eu
cd "$(dirname "$0")/.."

printf 'Admin email: '
read -r ADMIN_EMAIL
printf 'Password (12+ characters, not shown): '
stty -echo
trap 'stty echo' EXIT INT TERM
read -r ADMIN_PASSWORD
stty echo
echo
export ADMIN_EMAIL ADMIN_PASSWORD

# -e NAME without a value passes it from this process's environment, so the
# password is never part of a command line.
docker compose run --rm --no-deps -e ADMIN_EMAIL -e ADMIN_PASSWORD shop-api dist/cli/create-admin.js
