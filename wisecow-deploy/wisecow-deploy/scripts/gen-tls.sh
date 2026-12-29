#!/usr/bin/env bash
# Usage: ./scripts/gen-tls.sh wisecow.1.2.3.4.nip.io
# Creates a self-signed certificate and stores it as the Kubernetes secret wisecow-tls.
set -euo pipefail
HOST="${1:?usage: $0 <hostname>}"
TMP="$(mktemp -d)"
openssl req -x509 -nodes -newkey rsa:2048 -days 365 \
  -keyout "$TMP/tls.key" -out "$TMP/tls.crt" \
  -subj "/CN=${HOST}" -addext "subjectAltName=DNS:${HOST}"
kubectl create namespace wisecow --dry-run=client -o yaml | kubectl apply -f -
kubectl -n wisecow create secret tls wisecow-tls \
  --cert="$TMP/tls.crt" --key="$TMP/tls.key" --dry-run=client -o yaml | kubectl apply -f -
rm -rf "$TMP"
echo "TLS secret wisecow-tls created for ${HOST}"
