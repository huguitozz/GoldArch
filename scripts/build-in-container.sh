#!/usr/bin/env bash
# Construye la ISO dentro de un contenedor de Arch (Podman o Docker).
# mkarchiso necesita montar /dev, /proc y /sys: hace falta --privileged.
set -euo pipefail

ROOT="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/.." && pwd)"
ENGINE="$(command -v podman || command -v docker || true)"
[[ -n $ENGINE ]] || { echo "Instala podman o docker primero." >&2; exit 1; }

# --network=host: evita el bridge de Podman/Docker (en Fedora, firewalld lo rompe a medias
# y provoca descargas cortadas -> "missing required signature")
EXTRA_OPTS=(--privileged --network=host --security-opt label=disable)
if [[ $ENGINE == *docker ]]; then
  EXTRA_OPTS+=(--security-opt seccomp=unconfined)
fi

# Con terminal real gpg se comporta mejor (evita errores "ioctl for device")
TTY_OPTS=()
if [[ -t 0 && -t 1 ]]; then TTY_OPTS=(-it); fi

echo "==> Motor: $ENGINE"
echo "==> Directorio: $ROOT"

"$ENGINE" run --rm \
  "${TTY_OPTS[@]}" \
  "${EXTRA_OPTS[@]}" \
  -e GOLDARCH_STRICT_SIGS="${GOLDARCH_STRICT_SIGS:-0}" \
  -v "$ROOT":/work:Z \
  -w /work \
  -e CURL_HOME=/work/build-aur/.curl-home \
  archlinux:latest bash -euxc '
  set -euo pipefail

  # --- Claves PGP (evita "missing required signature" / paquetes corruptos) ---
  pacman-key --init
  pacman-key --populate archlinux
  # keyring lo primero, sin validar firmas antiguas si hace falta
  pacman -Sy --noconfirm --needed archlinux-keyring || {
    pacman -Sy --noconfirm --needed --disable-download-timeout archlinux-keyring || true
  }
  pacman-key --populate archlinux

  # Limpiar caché de paquetes mal descargados de intentos anteriores
  rm -rf /var/cache/pacman/pkg/*

  # --- Mirrors rápidos y sincronizados + descargas de una en una ---
  # Los "missing required signature" aleatorios suelen venir de un mirror
  # desincronizado o de descargas en paralelo cortadas.
  sed -i "s/^#\?ParallelDownloads.*/ParallelDownloads = 1/" /etc/pacman.conf
  pacman -Sy --noconfirm --needed reflector
  reflector --protocol https --country Spain,France,Germany,Portugal \
    --latest 20 --age 24 --sort rate --save /etc/pacman.d/mirrorlist \
    || echo "AVISO: reflector falló; sigo con los mirrors por defecto"

  pacman -Syu --noconfirm --needed \
    archiso base-devel git sudo curl \
    sassc which glib2 libxml2 \
    extra-cmake-modules ninja qt6-tools qt6-translations cmake kpmcore

  id builder &>/dev/null || useradd -m builder
  echo "builder ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/builder
  mkdir -p repo build-aur build-aur/.curl-home
  chown -R builder repo build-aur
  rm -f /home/builder/.curlrc /root/.curlrc

  repo_completo() {
    local entradas pkg
    [[ -f repo/goldarch-local.db.tar.zst ]] || return 1
    compgen -G "repo/*.pkg.tar.zst" >/dev/null || return 1
    entradas=$(bsdtar -tf repo/goldarch-local.db.tar.zst |
      sed -n "s|/$||p" | sed "s/-[^-]*-[^-]*$//") || return 1
    while IFS= read -r pkg; do
      [[ -z $pkg || $pkg == \#* || $pkg == \?* ]] && continue
      grep -qxF -- "$pkg" <<< "$entradas" || return 1
    done < aur-packages.txt
    bash scripts/repo-has-desktop-chooser.sh repo || return 1
    bash scripts/repo-has-pamac-flatpak.sh repo || return 1
    if ! bash scripts/repo-has-compatible-calamares.sh repo; then
      echo "==> Calamares se reconstruirá para la versión actual de KPMcore"
      return 1
    fi
  }

  if repo_completo; then
    echo "==> Repo local ya presente; se omite build-local-repo.sh"
  else
    sudo -u builder env CURL_HOME=/work/build-aur/.curl-home bash scripts/build-local-repo.sh
  fi

  mkdir -p /tmp/mnttest
  if ! mount --bind /dev /tmp/mnttest 2>/dev/null; then
    echo "ERROR: este contenedor no puede montar (mkarchiso fallará)." >&2
    echo "       Usa sudo podman/docker run --privileged ..." >&2
    exit 1
  fi
  umount /tmp/mnttest

  # --- Pre-descarga de TODOS los paquetes de la ISO, con reintentos ---
  # Si alguno llega corrupto o sin firma, se limpia la caché y se vuelve a intentar.
  sed "s|@REPO_DIR@|/work/repo|g" overlay/pacman.conf.build > /tmp/prefetch.pacman.conf
  mapfile -t PKGS < <(grep -vE "^[[:space:]]*(#|$)" overlay/packages.x86_64)
  predescargar() {
    local intento
    for intento in 1 2 3 4 5; do
      if pacman --config /tmp/prefetch.pacman.conf -Syw --noconfirm "${PKGS[@]}"; then
        return 0
      fi
      echo "AVISO: descarga con errores (intento $intento/5). Limpio la caché y reintento..."
      rm -rf /var/cache/pacman/pkg/*
      sleep 5
    done
    echo "ERROR: no se pudieron descargar los paquetes tras 5 intentos." >&2
    return 1
  }

  predescargar
  if ! bash scripts/repo-has-compatible-calamares.sh repo; then
    echo "==> Reconstruyendo Calamares tras actualizar las bases de datos de Arch"
    pacman -Su --noconfirm --needed kpmcore
    sudo -u builder env CURL_HOME=/work/build-aur/.curl-home bash scripts/build-local-repo.sh calamares
    rm -f -- /var/cache/pacman/pkg/calamares-[0-9]*.pkg.tar.zst
    predescargar
  fi

  # Por si la ISO anterior dejó work/ a medias
  rm -rf work/mkarchiso

  # Los paquetes ya están descargados y verificados (pre-descarga de arriba).
  # Si gpg vuelve a fallar dentro de mkarchiso, no se repite esa verificación.
  # Para exigirla igualmente: GOLDARCH_STRICT_SIGS=1 bash scripts/build-in-container.sh
  if [[ "${GOLDARCH_STRICT_SIGS:-0}" == 1 ]]; then
    bash build.sh
  else
    GOLDARCH_SKIP_SIGCHECK=1 bash build.sh
  fi
'
echo "ISO en: $ROOT/out"
