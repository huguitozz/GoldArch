#!/usr/bin/env bash
# Gold Arch - construye la ISO con mkarchiso.
# Ejecutar como root en un Arch Linux (o VM/contenedor de Arch):  sudo ./build.sh
set -euo pipefail

ROOT="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
WORK="${WORK:-$ROOT/work}"
OUT="${OUT:-$ROOT/out}"
PROFILE="$WORK/profile"
OVERLAY="$ROOT/overlay"
REPO_DIR="$ROOT/repo"
RELENG=/usr/share/archiso/configs/releng

die() { echo "ERROR: $*" >&2; exit 1; }

[[ $EUID -eq 0 ]] || die "ejecuta con sudo:  sudo ./build.sh"
command -v mkarchiso >/dev/null || die "falta archiso:  sudo pacman -S archiso"
[[ -d $RELENG ]] || die "no encuentro $RELENG (¿archiso instalado?)"
[[ -f $REPO_DIR/goldarch-local.db.tar.zst ]] \
  || die "falta el repo local de paquetes AUR. Ejecuta antes, como usuario normal:  ./scripts/build-local-repo.sh"

bash "$ROOT/scripts/repo-has-desktop-chooser.sh" "$REPO_DIR" \
  || die "Calamares no incluye el selector de escritorio. Reconstruye el repositorio local con ./scripts/build-local-repo.sh."

bash "$ROOT/scripts/repo-has-compatible-calamares.sh" "$REPO_DIR" \
  || die "Calamares no coincide con la versión de KPMcore del repositorio. Reconstruye el repositorio local con ./scripts/build-local-repo.sh."

bash "$ROOT/scripts/repo-has-pamac-flatpak.sh" "$REPO_DIR" || die "Falta el complemento Flatpak de Pamac. Ejecuta ./scripts/build-local-repo.sh."

echo "==> Preparando el perfil en $PROFILE (partiendo de releng)"
rm -rf "$PROFILE" "$WORK/mkarchiso"
mkdir -p "$WORK" "$OUT"
cp -a "$RELENG" "$PROFILE"
AIR="$PROFILE/airootfs"

# --- profiledef.sh -----------------------------------------------------------
sed -i \
  -e 's|^iso_name=.*|iso_name="goldarch"|' \
  -e 's|^iso_publisher=.*|iso_publisher="Gold Arch"|' \
  -e 's|^iso_application=.*|iso_application="Gold Arch Live/Installer"|' \
  -e 's|^iso_label=.*|iso_label="GOLDARCH_$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y%m)"|' \
  "$PROFILE/profiledef.sh"

cat >> "$PROFILE/profiledef.sh" <<'PEOF'

# --- Gold Arch: permisos de nuestros scripts ---
file_permissions+=(
  ["/usr/local/bin/goldarch-instalar"]="0:0:755"
  ["/usr/local/bin/goldarch-live-setup"]="0:0:755"
  ["/usr/local/bin/goldarch-postinstall"]="0:0:755"
  ["/usr/local/bin/goldarch-perfil"]="0:0:755"
  ["/usr/local/bin/goldarch-primer-inicio"]="0:0:755"
  ["/usr/local/bin/goldarch-nvidia"]="0:0:755"
  ["/root/goldarch-desktop-defaults.sh"]="0:0:755"
  ["/usr/share/goldarch/live/goldarch-instalar.desktop"]="0:0:755"
  ["/etc/sudoers.d/goldarch-live"]="0:0:440"
)
PEOF

# --- paquetes y pacman.conf -------------------------------------------------
cp "$OVERLAY/packages.x86_64" "$PROFILE/packages.x86_64"

# Paquetes opcionales del AUR: solo los que se compilaron bien (están en la base de datos del repo local)
OPT_FILE="$OVERLAY/packages.optional"
if [[ -f $OPT_FILE ]]; then
  list_repo() { if command -v bsdtar >/dev/null; then bsdtar -tf "$1"; else tar --zstd -tf "$1"; fi; }
  # Entradas de la base de datos: "nombre-pkgver-pkgrel/"; quitamos "-pkgver-pkgrel"
  mapfile -t EN_REPO < <(list_repo "$REPO_DIR/goldarch-local.db.tar.zst" | sed -n 's#/$##p' | sed 's/-[^-]*-[^-]*$//' | sort -u)
  echo "# --- Opcionales del AUR que se compilaron ---" >> "$PROFILE/packages.x86_64"
  while read -r pkg; do
    [[ -z $pkg || $pkg == \#* ]] && continue
    if printf '%s\n' "${EN_REPO[@]}" | grep -qxF -- "$pkg"; then
      echo "==> Incluyo opcional: $pkg"
      echo "$pkg" >> "$PROFILE/packages.x86_64"
    else
      echo "AVISO: el opcional '$pkg' no está en el repo local; la ISO saldrá sin él." >&2
    fi
  done < "$OPT_FILE"
fi
sed "s|@REPO_DIR@|$REPO_DIR|g" "$OVERLAY/pacman.conf.build" > "$PROFILE/pacman.conf"

# Dentro de algunos contenedores gpg falla en el pacstrap de mkarchiso
# ("GPGME error: Inappropriate ioctl for device"). El script de contenedor ya
# habrá descargado y VERIFICADO todos los paquetes antes; si activa esta variable,
# mkarchiso los instala desde esa caché sin repetir la verificación.
if [[ ${GOLDARCH_SKIP_SIGCHECK:-0} == 1 ]]; then
  echo "AVISO: verificación de firmas desactivada solo para mkarchiso (paquetes ya verificados en la pre-descarga)"
  sed -i '0,/^SigLevel.*/s//SigLevel = Never/' "$PROFILE/pacman.conf"
fi

# --- airootfs: quitar lo de releng que no queremos ---------------------------
rm -rf "$AIR/etc/systemd/system"
rm -f  "$AIR/etc/ssh/sshd_config.d/10-archiso.conf"

# archiso >= 90 quitó etc/mkinitcpio.d/linux.preset: el preset lo crea el
# paquete del kernel (linux-zen). Los hooks live van en mkinitcpio.conf.d/archiso.conf.
if [[ -f $AIR/etc/mkinitcpio.d/linux.preset ]]; then
  # Compatibilidad con archiso antiguo
  sed -e 's/vmlinuz-linux/vmlinuz-linux-zen/g' \
      -e '/^[[:space:]]*ALL_config=/d' \
      -e 's/initramfs-linux/initramfs-linux-zen/g' \
      "$AIR/etc/mkinitcpio.d/linux.preset" > "$AIR/etc/mkinitcpio.d/linux-zen.preset"
  rm -f "$AIR/etc/mkinitcpio.d/linux.preset"
elif [[ -d $AIR/etc/mkinitcpio.conf.d ]]; then
  echo "==> archiso moderno: sin linux.preset (hooks en mkinitcpio.conf.d, preset del kernel zen)"
else
  echo "AVISO: no hay mkinitcpio.d/linux.preset ni mkinitcpio.conf.d; revisa archiso" >&2
fi

# --- overlay propio ----------------------------------------------------------
cp -a "$OVERLAY/airootfs/." "$AIR/"

# libpamac-full requiere snapd. Evita también la activación por socket.
mkdir -p "$AIR/etc/systemd/system"
for unit in snapd.service snapd.socket; do
  ln -sfn /dev/null "$AIR/etc/systemd/system/$unit"
done

# Calamares conserva las apps comunes y retira solo los paquetes del escritorio no elegido.
for desktop in Plasma Hyprland; do
  manifest="$AIR/usr/share/goldarch/packages-${desktop,,}"
  awk -v header="# --- Escritorio $desktop ---" '
    /^# --- / { selected = ($0 == header); next }
    selected && NF && $1 !~ /^#/ { print $1 }
  ' "$PROFILE/packages.x86_64" > "$manifest"
  [[ -s $manifest ]] || { echo "ERROR: falta el listado de paquetes de $desktop." >&2; exit 1; }
done

# fondo del menú de arranque de la ISO (syslinux, BIOS)
[[ -f $PROFILE/syslinux/splash.png ]] && cp "$OVERLAY/boot/splash.png" "$PROFILE/syslinux/splash.png"

# zona horaria por defecto
ln -sf /usr/share/zoneinfo/Europe/Madrid "$AIR/etc/localtime"

# --- servicios habilitados (live E instalado: la squashfs es el sistema final) -
S="$AIR/etc/systemd/system"
U=/usr/lib/systemd/system
mkdir -p "$S"/{multi-user.target.wants,timers.target.wants,sockets.target.wants,sysinit.target.wants,network-online.target.wants}
ln -sf $U/sddm.service                  "$S/display-manager.service"
ln -sf $U/NetworkManager.service        "$S/multi-user.target.wants/NetworkManager.service"
ln -sf $U/NetworkManager-dispatcher.service "$S/dbus-org.freedesktop.nm-dispatcher.service"
ln -sf $U/NetworkManager-wait-online.service "$S/network-online.target.wants/NetworkManager-wait-online.service"
ln -sf $U/bluetooth.service             "$S/multi-user.target.wants/bluetooth.service"
ln -sf $U/earlyoom.service              "$S/multi-user.target.wants/earlyoom.service"
ln -sf $U/systemd-resolved.service      "$S/multi-user.target.wants/systemd-resolved.service"
ln -sf $U/systemd-resolved.service      "$S/dbus-org.freedesktop.resolve1.service"
ln -sf $U/fstrim.timer                  "$S/timers.target.wants/fstrim.timer"
ln -sf $U/reflector.timer               "$S/timers.target.wants/reflector.timer"
ln -sf $U/cups.socket                   "$S/sockets.target.wants/cups.socket"
ln -sf $U/systemd-timesyncd.service     "$S/sysinit.target.wants/systemd-timesyncd.service"
# solo live (lo elimina goldarch-postinstall al instalar)
ln -sf /etc/systemd/system/goldarch-live-setup.service "$S/multi-user.target.wants/goldarch-live-setup.service"

# --- cargadores de arranque: releng asume el kernel "linux" ------------------
for d in grub syslinux efiboot; do
  [[ -d $PROFILE/$d ]] || continue
  # Solo las entradas gráficas de Archiso. Las entradas de accesibilidad conservan su salida.
  find "$PROFILE/$d" -type f \( -name '*.cfg' -o -name '*.conf' \) |
    while IFS= read -r entry; do
      sed -Ei \
        -e 's/vmlinuz-linux/vmlinuz-linux-zen/g' \
        -e 's/initramfs-linux/initramfs-linux-zen/g' \
        -e 's/Arch Linux install medium/Gold Arch/g' \
        -e '/^[[:space:]]*(linux(efi)?|append|options)[[:space:]].*archisobasedir=/I {
          /accessibility=on|(^|[[:space:]])splash([[:space:]]|$)/! s/$/ quiet splash/
        }' "$entry"
    done
done

# --- construir ---------------------------------------------------------------
echo "==> Ejecutando mkarchiso (tarda un buen rato y necesita varios GB libres)"
mkarchiso -v -w "$WORK/mkarchiso" -o "$OUT" "$PROFILE"

[[ -n ${SUDO_USER:-} ]] && chown -R "$SUDO_USER":"$SUDO_USER" "$OUT" 2>/dev/null || true
echo "==> Listo. ISO en: $OUT"
ls -lh "$OUT"/*.iso
