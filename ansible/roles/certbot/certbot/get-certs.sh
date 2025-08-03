#!/usr/bin/env bash

set -x

certbot certonly \
  --quiet \
  --agree-tos \
  --email certbot_email \
  --dns-cloudflare \
  --dns-cloudflare-credentials /root/certbot/credentials.ini \
  --domain 'certbot_domain' \
  --server https://acme-v02.api.letsencrypt.org/directory
