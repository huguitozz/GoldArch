# Gold Arch

Distribución basada en Arch Linux con KDE Plasma, pensada para uso diario y gaming, con Brisa oscuro y un dock de aplicaciones.

> **Estado: v0.1, sin probar.** El proyecto se escribió sin poder compilar ni arrancar la ISO. Espera tener que ajustar cosas en las primeras compilaciones (nombres de paquetes, IDs de tema, configuración de Calamares). Prueba siempre en una VM antes de instalar en hardware real.

<p align="center"><img src="docs/logo.png" width="420" alt="Gold Arch"></p>

## Qué incluye

| Área | Detalle |
|---|---|
| Base | Arch Linux, kernel `linux-zen`, repos `core`/`extra`/`multilib` |
| Escritorio | KDE Plasma 6 (Wayland), SDDM |
| Estética | Tema Brisa oscuro de KDE Plasma, con iconos y controles de ventana de Brisa. El panel superior reúne el menú, la bandeja del sistema y el reloj |
| Dock | Panel nativo de Plasma, flotante y centrado, con aplicaciones ancladas y abiertas. Se aparta cuando una ventana lo cubre |
| Instalador | Calamares (gráfico), BIOS y UEFI, GRUB con `os-prober` (detecta Windows) |
| Rendimiento | ZRAM (zstd, la mitad de la RAM, máx. 8 GB), `sysctl` para zram y juegos, planificador de E/S por tipo de disco, `earlyoom`, `fstrim.timer`, `reflector.timer`, `nowatchdog` y `zswap` desactivado |
| Portátil / PC | Al instalar se detecta el tipo de equipo y se activa **TLP** en portátiles. En el primer inicio de sesión se pregunta de nuevo para confirmarlo. Se cambia cuando quieras con `goldarch-perfil laptop` o `goldarch-perfil desktop` |
| Gaming | Steam, Lutris, Heroic Games Launcher, Wine, GameMode, MangoHud, Gamescope, Vulkan 32 y 64 bits, `vm.max_map_count` alto |
| NVIDIA | `sudo goldarch-nvidia` (módulos abiertos con DKMS; GPUs Turing y posteriores) |
| Apps | Brave, Discord, Dolphin, Kitty, Konsole, Kate, Okular, Gwenview, Spectacle, **Pamac** (gestor gráfico: pacman y AUR; sin Snap), mpv |

## Cómo construir la ISO

`mkarchiso` necesita las herramientas de Arch (pacman, etc.), así que hay que construirla en un entorno Arch. **No hace falta instalar Arch**: sirve un contenedor.

| Dónde estés | Qué usar |
|---|---|
| Fedora, Ubuntu, Debian, WSL2 en Windows | Contenedor Arch con Podman o Docker (opción A) |
| Arch (real o en VM) | Directamente (opción B) |

Necesitas ~25 GB libres e internet. En Windows usa WSL2 y trabaja dentro de su sistema de ficheros (`~/`), no en `/mnt/c`.

**Opción A: contenedor (cualquier distro)**

```bash
bash scripts/build-in-container.sh
```

**Opción B: en Arch**

```bash
# 1) Prepara Calamares, Pamac, Brave y Heroic del AUR en un repo local.
#    Como usuario normal, NO root. Instala cada paquete en tu sistema (ver nota abajo).
bash scripts/build-local-repo.sh

# 2) Construye la ISO (necesita root)
sudo bash build.sh
```

La ISO queda en `out/`. Para probarla en una VM con QEMU y UEFI (en Arch):

```bash
run_archiso -u -i out/goldarch-*.iso
```

### Notas

- Si `mkarchiso` falla por un paquete inexistente, quítalo o cámbialo en `overlay/packages.x86_64`.
- El gestor de software es `libpamac-aur` + `pamac-aur` (AUR, sin Snap). No uses `pamac-aur` junto a `libpamac-full`: `pamac-aur` exige `libpamac-aur>=12` y `libpamac-full` entra en conflicto con ese paquete y además depende de `snapd`.
- Si falla la compilación de algún paquete obligatorio del AUR, mira `aur-packages.txt` (prueba la variante `-git`). `build-local-repo.sh` comprueba antes de compilar que existan.
- Si `makepkg` falla con `mv: cannot stat '...file.part'`, suele ser un `.curlrc` con `-O` o una descarga a medias. Los scripts ya usan `CURL_HOME` limpio y reintentan 3 veces.
- `build-local-repo.sh` instala los paquetes compilados en tu sistema porque los siguientes los necesitan como dependencia. Hazlo mejor dentro de una VM o contenedor de Arch.
- Los paquetes del AUR del repo local **no se actualizan solos** en el sistema instalado: recompila la ISO o instálalos a mano.

## Estructura

```
build.sh                      Prepara el perfil a partir de archiso/releng y ejecuta mkarchiso
aur-packages.txt              Paquetes AUR a compilar (en orden; `?` = opcional)
scripts/build-local-repo.sh   Compila el AUR y crea el repo local
scripts/build-in-container.sh Hace todo el proceso dentro de un contenedor Arch
overlay/
  packages.x86_64             Lista de paquetes de la ISO (y del sistema instalado)
  packages.optional           Lista de paquetes opcionales del AUR
  pacman.conf.build           pacman.conf para construir (con multilib y repo local)
  airootfs/                   Archivos que se copian encima del sistema
    etc/                      zram, sysctl, udev, sddm, skel (GTK), calamares/ (módulos)
    usr/local/bin/            goldarch-* (instalador, perfil, postinstall, primer inicio, nvidia)
    usr/share/goldarch/          layout.js (barra + dock) y archivos solo-live
    usr/share/calamares/      branding del instalador
```

## Cómo funciona por dentro

- La ISO usa la **squashfs de archiso como sistema a instalar** (Calamares la despliega con `unpackfs`). Por eso todo lo que ves en la sesión live es lo que se instala.
- El usuario `live` se crea en la sesión live. El instalador copia la imagen base de la ISO y ejecuta `goldarch-postinstall` en el sistema instalado. El script elimina el autologin y el sudo sin contraseña de la sesión live, restaura el preset de mkinitcpio y bloquea la contraseña de root. Si falla un paso obligatorio, Calamares recibe el error. La desinstalación de Calamares se intenta durante la limpieza.

El particionado automático con LUKS queda deshabilitado hasta validar el arranque de la raíz cifrada. En UEFI, la instalación de GRUB usa su propia entrada y conserva el cargador de respaldo de la ESP.
- Brisa oscuro se configura en `/etc/xdg/kdeglobals`. Durante la compilación, `customize_airootfs.sh` instala `layout.js` como disposición inicial del tema para la sesión live y las nuevas cuentas.

## Personalizar

- **Nombre y branding:** `build.sh` (`iso_name`), `overlay/airootfs/etc/os-release`, `usr/share/calamares/branding/goldarch/`.
- **Paquetes:** `overlay/packages.x86_64` (obligatorios) y `overlay/packages.optional` (AUR opcionales).
- **Otro tema:** cambia los paquetes `colloid-*` en `aur-packages.txt` y `packages.optional`, y ajusta la búsqueda en `goldarch-primer-inicio`.
- **ZRAM:** `overlay/airootfs/etc/systemd/zram-generator.conf`.
- **Inicio de sesión:** SDDM usa [SilentSDDM 1.5.1](https://github.com/uiriansan/SilentSDDM), con Ventura oscuro tanto en la portada del tema como al introducir la contraseña. La sesión live conserva el acceso automático, así que el tema se ve al cerrar sesión.
- **Fondos:** Ventura oscuro es el fondo inicial de la sesión live y de las nuevas cuentas. Gold Arch, con el logo reducido, está disponible en el selector de fondos de Plasma.
- **Dock y barra:** `overlay/airootfs/usr/share/goldarch/layout.js`.
- **Pasos del instalador:** `overlay/airootfs/etc/calamares/settings.conf`.

## Pendiente / ideas

- Probar y depurar la primera ISO real (instalación BIOS y UEFI, dual boot).
- Fondo de pantalla, logo y tema de GRUB propios.
- Detección e instalación automática de NVIDIA.
- Repo propio para recibir actualizaciones de los paquetes del AUR.

## Paquetes AUR locales (`local-aur/`)

Si algún PKGBUILD del AUR no empaqueta bien en contenedor, puedes poner una copia corregida en
`local-aur/<nombre>/PKGBUILD`: `build-local-repo.sh` la usa en lugar del AUR. Ahora mismo no hay ninguna.

- Pamac en la ISO es **12.x** (`libpamac-aur` + `pamac-aur`). No uses `libpamac-flatpak` (11.7) con `pamac-cli` 12: Meson falla con *need pamac >=12.0 found 11.7.4*. Flatpak se incluye por separado. Para usar Flathub, configura el remoto en Flatpak.

## Si falla la construcción

- **`GPGME error: Inappropriate ioctl for device` y luego `missing required signature`:** `gpg` falla dentro del `pacstrap` de mkarchiso en el contenedor (no es un problema de descarga). El script pre-descarga y verifica todos los paquetes con reintentos y después deja que mkarchiso los instale sin repetir la verificación. Si prefieres exigirla otra vez: `GOLDARCH_STRICT_SIGS=1 sudo -E bash scripts/build-in-container.sh`. En un Arch real (VM) esto no ocurre.
- **`mount: ... permission denied` en `mkarchiso`:** ejecuta el script con `sudo` (Podman rootful) para que el contenedor pueda montar `/dev`.
- **Recompilar desde cero:** `sudo rm -rf work out repo build-aur` (conserva `local-aur/`).

- **El tema no se aplica o se ve distinto:** prueba con una cuenta nueva. Plasma conserva la disposición que ya tiene guardada cada usuario.
- **Un paquete opcional no compiló:** lo verás como `AVISO` en la salida de `build-local-repo.sh`. Puedes reintentar solo con `sudo rm -rf repo build-aur` y volver a lanzar el proceso, o dejar la ISO sin él.
- **Error de Calamares `Failed to load preset ... linux.preset`:** corregido con `etc/calamares/modules/initcpio.conf` (`kernel: linux-zen`).

## Pantalla de arranque

Plymouth muestra el logo de Gold Arch sobre negro en la ISO live y en las instalaciones nuevas. Pulsa **Esc** durante la pantalla gráfica para ver los mensajes de arranque. Para iniciar una vez en modo texto, puedes editar la entrada de arranque y quitar el parámetro `splash`.

## Actualizaciones de SilentSDDM

La ISO instala `goldarch-silent-theme` como paquete. El fondo Ventura y el archivo
`configs/default.conf.user` se instalan por separado, así que las actualizaciones
del paquete no los sobrescriben.

El workflow **SilentSDDM** comprueba semanalmente la última versión de upstream.
Para publicar una versión, revisa y actualiza `local-aur/goldarch-silent-theme/theme/`,
las fuentes si cambian y `pkgver`/`pkgrel`. Mantén la ruta `configs/default.conf`
para que SDDM siga encontrando la configuración de GoldArch. Ejecuta el workflow
manualmente desde `main` para construir y firmar el paquete.

Antes de la primera publicación, configura en GitHub Actions el secreto
`GOLDARCH_PACMAN_SIGNING_KEY` con una clave privada dedicada a firmar paquetes,
exportada en formato ASCII y apta para firma no interactiva. Guarda una copia
segura y comprueba la huella de su clave pública fuera del canal de descarga.

Tras la primera publicación, importa la clave pública `goldarch.asc` de la
release `pacman`, verifica su huella y fírmala localmente con `pacman-key`.
Añade a `/etc/pacman.conf`, después de los repositorios oficiales:

```ini
[goldarch]
SigLevel = Required
Server = https://github.com/huguitozz/GoldArch/releases/download/pacman
```

A partir de ahí, `sudo pacman -Syu` actualizará el tema cuando haya una versión
más reciente publicada. Las instalaciones anteriores al empaquetado ya tienen
los archivos del tema sin propietario en pacman. Haz una copia de ese tema y
migra sus archivos antes de instalar el paquete para evitar conflictos.
