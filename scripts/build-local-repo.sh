#!/usr/bin/env bash
# Compila los paquetes de aur-packages.txt y crea el repo local ./repo
# que usa build.sh. Ejecutar como USUARIO NORMAL (makepkg no funciona como root).
#
# - Si existe local-aur/<paquete>/PKGBUILD se usa ese en lugar del AUR.
# - Las líneas que empiezan por "?" son opcionales: si fallan, se avisa y se sigue.
set -euo pipefail

[[ $EUID -ne 0 ]] || { echo "No lo ejecutes como root." >&2; exit 1; }

ROOT="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/.." && pwd)"
REPO="$ROOT/repo"
BUILD="$ROOT/build-aur"
LIST="$ROOT/aur-packages.txt"
LOCAL="$ROOT/local-aur"

selection=${1:-all}
case "$selection" in
  all) ;;
  calamares)
    [[ -f $REPO/goldarch-local.db.tar.zst ]] || {
      echo "ERROR: primero construye el repositorio local completo." >&2
      exit 1
    }
    ;;
  *) echo "Uso: $0 [calamares]" >&2; exit 1 ;;
esac

export CURL_HOME="$BUILD/.curl-home"
mkdir -p "$CURL_HOME"

sudo pacman -S --needed --noconfirm \
  base-devel git archiso curl \
  sassc which glib2 libxml2 \
  extra-cmake-modules ninja qt6-tools qt6-translations \
  cmake pkgconf

mkdir -p "$REPO" "$BUILD" "$LOCAL"

# Lee aur-packages.txt: imprime "nombre opcional(0|1)" por línea útil
lista() {
  local raw pkg opt
  while read -r raw; do
    [[ -z $raw || $raw == \#* ]] && continue
    opt=0; pkg=$raw
    if [[ $raw == \?* ]]; then opt=1; pkg=${raw#\?}; fi
    [[ $selection == all || $pkg == "$selection" ]] || continue
    echo "$pkg $opt"
  done < "$LIST"
}

echo "==> Comprobando paquetes (AUR o local-aur/)"
fail=0
declare -A OMITIR=()
while read -r pkg opt; do
  [[ -f $LOCAL/$pkg/PKGBUILD ]] && { echo "    $pkg -> local-aur/$pkg"; continue; }
  if git ls-remote --heads "https://aur.archlinux.org/${pkg}.git" </dev/null 2>/dev/null | grep -q .; then
    continue
  fi
  if [[ $opt -eq 1 ]]; then
    echo "AVISO: el paquete opcional '$pkg' no está en el AUR; se omite." >&2
    OMITIR[$pkg]=1
  else
    echo "ERROR: '$pkg' no está en el AUR ni en local-aur/." >&2
    git ls-remote --heads "https://aur.archlinux.org/${pkg}-git.git" 2>/dev/null | grep -q . \
      && echo "       Existe '${pkg}-git'." >&2
    fail=1
  fi
done < <(lista)
[[ $fail -eq 0 ]] || exit 1

build_pkg() {
  local pkg=$1
  local dir=$BUILD/$pkg
  local attempt
  (
    cd "$dir"
    for attempt in 1 2 3; do
      rm -f -- ./*.part 2>/dev/null || true
      if makepkg -sfc --noconfirm; then
        return 0
      fi
      echo "AVISO: makepkg falló en $pkg (intento $attempt/3). Reintentando..." >&2
      sleep $((attempt * 2))
    done
    echo "ERROR: no se pudo compilar $pkg tras 3 intentos." >&2
    return 1
  )
}

# Devuelve distinto de 0 si algo falla (sin depender de "set -e", que se desactiva dentro de "if")
procesar() {
  local pkg=$1
  echo "==> $pkg"
  rm -rf "${BUILD:?}/$pkg"
  if [[ -f $LOCAL/$pkg/PKGBUILD ]]; then
    cp -a "$LOCAL/$pkg" "$BUILD/$pkg" || return 1
  else
    git clone --depth 1 "https://aur.archlinux.org/$pkg.git" "$BUILD/$pkg" || return 1
  fi
  [[ -f $BUILD/$pkg/PKGBUILD ]] || { echo "ERROR: $BUILD/$pkg no tiene PKGBUILD." >&2; return 1; }
  if [[ $pkg == libpamac-aur ]]; then
    # Activar el complemento en la receta del AUR antes de resolver dependencias.
    sed -i 's/^ENABLE_FLATPAK=0$/ENABLE_FLATPAK=1/' "$BUILD/$pkg/PKGBUILD" || return 1
    grep -qx 'ENABLE_FLATPAK=1' "$BUILD/$pkg/PKGBUILD" || {
      echo "ERROR: revisa la opción Flatpak de libpamac-aur en el PKGBUILD." >&2
      return 1
    }
  fi
  build_pkg "$pkg" || return 1
  if [[ $pkg == calamares ]]; then
    # El binario recién compilado sustituye a cualquier Calamares de la caché.
    rm -f -- "$REPO"/calamares-[0-9]*.pkg.tar.zst || return 1
  fi
  cp -f "$BUILD/$pkg"/*.pkg.tar.zst "$REPO/" || return 1
  sudo pacman -U --noconfirm --needed "$BUILD/$pkg"/*.pkg.tar.zst || return 1
}

fallidos=()
while read -r pkg opt; do
  [[ -n ${OMITIR[$pkg]:-} ]] && continue
  if procesar "$pkg" </dev/null; then
    continue
  fi
  if [[ $opt -eq 1 ]]; then
    echo "AVISO: '$pkg' (opcional) falló; la ISO saldrá sin él." >&2
    fallidos+=("$pkg")
  else
    echo "ERROR: '$pkg' es obligatorio y falló." >&2
    exit 1
  fi
done < <(lista)

echo "==> Creando base de datos del repo"
rm -f "$REPO"/goldarch-local.db* "$REPO"/goldarch-local.files*
repo-add "$REPO/goldarch-local.db.tar.zst" "$REPO"/*.pkg.tar.zst

if (( ${#fallidos[@]} + ${#OMITIR[@]} > 0 )); then
  echo "==> Opcionales que NO se incluirán: ${fallidos[*]:-} ${!OMITIR[*]}" >&2
fi
echo "==> Repo listo en $REPO. Ahora:  sudo ./build.sh"
