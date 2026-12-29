#!/usr/bin/env bash
# Modo 2050 v2 — instalador de 1 comando para Raspberry Pi 4
#   curl -fsSL https://is.gd/modo2050 | sudo bash
set -euo pipefail

BASE="${MODO2050_RELEASE_BASE:-https://github.com/deyvijavier-afk/deyvijavier-afk.github.io/releases/download/modo2050-latest}"

if [ "$(id -u)" -ne 0 ] && [ -z "${MODO2050_PREFIX:-}" ]; then
  echo "Hay que correrlo con sudo:"
  echo "  curl -fsSL https://is.gd/modo2050 | sudo bash"
  exit 1
fi

case "$(uname -m)" in
  aarch64|arm64) ;;
  *) echo "AVISO: esto está hecho para Raspberry Pi 4 de 64 bits (aarch64); aquí es $(uname -m)." ;;
esac

command -v curl >/dev/null 2>&1 || { echo "Falta curl. Instálalo con: sudo apt-get install -y curl"; exit 1; }
command -v tar  >/dev/null 2>&1 || { echo "Falta tar."; exit 1; }

TMP="$(mktemp -d /tmp/modo2050-install.XXXXXX)"
trap 'rm -rf "$TMP"' EXIT

echo "=== Modo 2050 v2: descargando... ==="
curl -fsSL --retry 3 -o "$TMP/code.tar.gz" "$BASE/modo2050-v2-code.tar.gz"
if curl -fsSL --retry 2 -o "$TMP/code.sha256" "$BASE/modo2050-v2-code.tar.gz.sha256" 2>/dev/null; then
  (cd "$TMP" && sha256sum -c --quiet code.sha256) || { echo "La descarga llegó dañada. Vuelve a intentarlo."; exit 1; }
  echo "    Descarga verificada."
fi
mkdir -p "$TMP/src"
tar -xzf "$TMP/code.tar.gz" -C "$TMP/src" --strip-components=1

SEC_ARGS=()
if curl -fsSL --retry 3 -o "$TMP/secrets.enc" "$BASE/modo2050-v2-secrets.tar.gz.enc" 2>/dev/null; then
  SEC_ARGS=(env "MODO2050_SECRETS_FILE=$TMP/secrets.enc")
fi

"${SEC_ARGS[@]}" bash "$TMP/src/pi-installer/install-pi4.sh" "$@"
