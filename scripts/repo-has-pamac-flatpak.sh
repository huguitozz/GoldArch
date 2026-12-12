#!/usr/bin/env bash
# repo-add registra los archivos de cada paquete en el índice .files.
set -euo pipefail
bsdtar -xOf "$1/goldarch-local.files.tar.zst" --include 'libpamac-full-[0-9]*/files' |
  grep -E '^usr/lib/libpamac-flatpak[.]so([.][0-9]+)*$' >/dev/null
