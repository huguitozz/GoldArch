#!/usr/bin/env bash
# Comprueba el índice del repo, no los archivos de compilaciones anteriores.
set -euo pipefail

files_db="$1/goldarch-local.files.tar.zst"
[[ -r $files_db ]] || exit 1
bsdtar -xOf "$files_db" --include 'calamares-*/files' |
  grep -Fx 'usr/lib/calamares/modules/packagechooser/module.desc' >/dev/null
