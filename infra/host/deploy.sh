#!/bin/bash
# Runs on the host as root, started through Systems Manager. OpenTofu fills in the names
# and embeds the Compose file, so GitHub cannot change what happens here.
set -euo pipefail
umask 077

image="${repository}@{{ digest }}"
registry="${account}.dkr.ecr.eu-central-1.amazonaws.com"
export AWS_DEFAULT_REGION=eu-central-1 HOME=/root
install -d -m 700 /opt/${name}
cd /opt/${name}

# The assignment keeps set -e working: a missing parameter stops the deploy.
secret() { aws ssm get-parameter --name "/${name}/$1" --with-decryption --query Parameter.Value --output text; }
key_base=$(secret SECRET_KEY_BASE)
origin=$(secret ORIGIN_SECRET)
printf '%s\n' "SECRET_KEY_BASE=$key_base" "ORIGIN_SECRET=$origin" \
  "INTRO_URL=${intro_url}" "DEMO_URL=${demo_url}" "SOURCE_URL=${source_url}" > .env.app
echo "${compose}" | base64 -d > compose.yaml

aws ecr get-login-password | docker login --username AWS --password-stdin "$registry"
docker pull --quiet "$image"
docker logout "$registry"
docker tag "$image" ${name}:live

# The first run creates the SQLite databases and seeds them; later runs migrate.
docker compose run --rm -T app bin/rails db:prepare
docker compose up -d --wait --remove-orphans
docker image prune --all --force > /dev/null
