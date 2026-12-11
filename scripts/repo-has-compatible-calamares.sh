#!/usr/bin/env bash
# Compara la versión de KPMcore usada al compilar con la del repositorio de Arch.
set -euo pipefail

repo=$1
# El índice también puede incluir calamares-debug, generado por makepkg.
package=$(bsdtar -xOf "$repo/goldarch-local.db.tar.zst" --include 'calamares-*/desc' |
  awk '
    $0 == "%FILENAME%" { getline filename }
    $0 == "%NAME%" {
      getline
      if ($0 == "calamares") print filename
    }
  ')
if [[ -z $package || ! -f $repo/$package ]]; then
  echo "Calamares: no se encuentra el paquete que figura en el índice local." >&2
  exit 1
fi

built_with=$(bsdtar -xOf "$repo/$package" .BUILDINFO |
  awk -F ' = ' '$1 == "installed" && $2 ~ /^kpmcore-[0-9]/ { print $2 }')
version=$(LC_ALL=C pacman -Si kpmcore | awk '$1 == "Version" && $2 == ":" { print $3 }')
if [[ -z $version || $built_with != "kpmcore-$version-x86_64" ]]; then
  echo "Calamares: KPMcore de compilación: ${built_with:-desconocido}; KPMcore del repositorio: ${version:-desconocido}." >&2
  exit 1
fi
