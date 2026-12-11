#!/usr/bin/env bash
# Compara la versión de KPMcore usada al compilar con la del repositorio de Arch.
set -euo pipefail

repo=$1
package=$(bsdtar -xOf "$repo/goldarch-local.db.tar.zst" --include 'calamares-*/desc' |
  awk '$0 == "%FILENAME%" { getline; print }')
[[ -n $package && -f $repo/$package ]] || exit 1

built_with=$(bsdtar -xOf "$repo/$package" .BUILDINFO |
  awk -F ' = ' '$1 == "installed" && $2 ~ /^kpmcore-[0-9]/ { print $2 }')
version=$(LC_ALL=C pacman -Si kpmcore | awk '$1 == "Version" && $2 == ":" { print $3 }')
[[ -n $version && $built_with == "kpmcore-$version-x86_64" ]]
