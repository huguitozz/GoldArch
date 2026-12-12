# Gold Arch

GoldArch es una distribución basada en Arch Linux para uso diario y juegos. Arranca desde el USB con KDE Plasma y permite instalar **Plasma con Brisa oscuro** o **Hyprland con Dux Shell**.

> **Estado del proyecto · 12 de diciembre de 2026**
> GoldArch funciona en las pruebas realizadas. Se han probado la compilación de la ISO, la sesión live desde USB, la instalación con Calamares, el arranque de GoldArch desde GRUB y la actualización con `sudo pacman -Syu`. También se han usado los dos escritorios durante las pruebas.

<p align="center"><img src="docs/logo.png" width="420" alt="Gold Arch"></p>

## Qué incluye

| Área | Detalle |
|---|---|
| Base | Arch Linux, kernel `linux-zen`, repos `core`/`extra`/`multilib` |
| Escritorio | KDE Plasma 6 o Hyprland. Sesiones Wayland con SilentSDDM en Plasma o Dux Greeter en Hyprland |
| Estética | Tema Brisa oscuro de KDE Plasma, con iconos y controles de ventana de Brisa. El panel superior reúne el menú, la bandeja del sistema y el reloj |
| Plasma | Panel superior, dock flotante con aplicaciones ancladas y abiertas, Lámpara mágica y ventanas gelatinosas |
| Hyprland | Ventanas en mosaico, fondo Ventura, bordes dorados, Dux Shell con lanzador, barra y centro de control |
| Instalador | Calamares gráfico, instalación sin conexión, BIOS y UEFI. GRUB usa `os-prober` para detectar otros sistemas como Windows |
| Rendimiento | ZRAM (zstd, la mitad de la RAM, máx. 8 GB), `sysctl` para zram y juegos, planificador de E/S por tipo de disco, `earlyoom`, `fstrim.timer`, `reflector.timer`, `nowatchdog` y `zswap` desactivado |
| Portátil / PC | Al instalar se detecta el tipo de equipo y se activan **TLP** y **`tlp-pd`** en portátiles. Puedes cambiar entre ahorro, equilibrado y rendimiento desde el icono de batería de KDE. En el primer inicio de sesión se pregunta de nuevo para confirmarlo. Se cambia cuando quieras con `goldarch-perfil laptop` o `goldarch-perfil desktop` |
| Gaming | Steam, Lutris, Heroic Games Launcher, launcher oficial de Minecraft (Java Edition), Modrinth App, Wine, GameMode, MangoHud, Gamescope, Vulkan 32 y 64 bits, `vm.max_map_count` alto |
| NVIDIA | En el primer inicio detecta tarjetas compatibles y ofrece instalar `nvidia-open-dkms` para Zen. También se puede iniciar con `sudo goldarch-nvidia` |
| Apps | LibreOffice (interfaz en español), Brave, Discord, Nautilus (explorador predeterminado), Foot, Konsole, Kate, Okular, Gwenview, Spectacle, **Pamac** (gestor gráfico: pacman, AUR y Flatpak), mpv |

## Instalación y actualizaciones

Calamares arranca en Plasma desde la ISO. En el paso **Escritorio** elige **KDE Plasma** o **Hyprland**. Cada opción instala un único escritorio, funciona sin conexión y conserva las mismas aplicaciones de uso diario y juegos. Calamares propone un nombre de equipo editable a partir de tu primer nombre. Por ejemplo, si escribes Hugo, sugiere `hugo-goldarch`.

Los dos escritorios usan Ventura como fondo inicial. Puedes cambiarlo desde los ajustes de Plasma o Dux Shell. El fondo con el logotipo de GoldArch también está disponible.

La ISO incluye los paquetes necesarios para la sesión live y la instalación. Los gestores de inicio de sesión y el fondo Ventura funcionan sin conexión una vez creada la ISO. Calamares copia el sistema incluido en la imagen. El selector muestra una captura del escritorio elegido. Durante la instalación se usa esa captura como fondo.

| KDE Plasma | Hyprland con Dux Shell |
| --- | --- |
| ![Vista previa de Plasma](overlay/airootfs/usr/share/calamares/branding/goldarch/desktop-preview.png) | ![Vista previa de Hyprland](overlay/airootfs/usr/share/calamares/branding/goldarch/hyprland-preview.jpg) |

### Aplicaciones y actualizaciones

Plasma incluye Pamac y Discover. Hyprland incluye solo Pamac como tienda gráfica. Ambos escritorios tienen Flathub y las actualizaciones de Flatpak activadas en Pamac. Snap viene instalado como dependencia de Pamac y está desactivado por defecto. Las búsquedas de Pamac incluyen los repositorios oficiales, AUR y Flatpak.

- **Repositorios oficiales:** ejecuta `sudo pacman -Syu` para actualizar el escritorio elegido, el kernel Zen y los demás paquetes de los repositorios oficiales.
- **AUR:** aplica en Pamac las actualizaciones de SilentSDDM, Brave, Heroic y otros paquetes del AUR. La ISO trae habilitadas las opciones **AUR** y **Buscar actualizaciones del AUR**. El fondo Ventura se conserva al actualizar el tema.
- **Flatpak** se actualiza desde Pamac o con `flatpak update`. En Plasma también puedes usar Discover.

## Arranque dual

La ISO incluye `ntfs-3g` y `ntfsprogs`, que aportan el controlador y las herramientas de NTFS, entre ellas `ntfsresize`.

Arranca la ISO en el mismo modo que Windows, normalmente UEFI. En **Particiones**, Calamares muestra **Instalar junto a** cuando detecta una partición compatible con la instalación en paralelo. Comprueba en el resumen qué particiones va a cambiar antes de confirmar.

Si la opción no aparece, puedes liberar espacio desde Administración de discos de Windows y dejarlo sin asignar. Haz una copia de seguridad antes de redimensionar. Si usas BitLocker, guarda la clave de recuperación y reduce la partición desde Windows. Apaga Windows por completo y desactiva el inicio rápido antes de acceder a sus particiones desde Linux.

En **Particionado manual**, crea la raíz de GoldArch (`/`) en el espacio libre. En UEFI, monta la partición EFI existente en `/boot/efi` **sin formatearla**. GoldArch instala su propio GRUB y muestra su menú durante cinco segundos. Añade Windows cuando `os-prober` lo detecta. Windows Boot Manager también puede seguir disponible en el menú UEFI.

Si ya usas el GRUB de otra distribución y quieres conservarlo como menú principal en **UEFI**, selecciona esa distribución en el menú de arranque del firmware. Desde allí, habilita `os-prober` y regenera el menú con la herramienta de esa distribución. En Debian o Ubuntu puedes usar `sudo update-grub` después de instalar y habilitar `os-prober`. Calamares conserva los archivos de los cargadores EFI existentes. En BIOS, instalar GRUB en el mismo disco puede sustituir el código de arranque del otro GRUB.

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
# 1) Prepara en un repositorio local los paquetes del AUR de aur-packages.txt.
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
- Si falla la compilación de algún paquete obligatorio del AUR, mira `aur-packages.txt` (prueba la variante `-git`). `build-local-repo.sh` comprueba antes de compilar que existan.
- Si `makepkg` falla con `mv: cannot stat '...file.part'`, suele ser un `.curlrc` con `-O` o una descarga a medias. Los scripts ya usan `CURL_HOME` limpio y reintentan 3 veces.
- `build-local-repo.sh` instala los paquetes compilados en tu sistema porque los siguientes los necesitan como dependencia. Hazlo mejor dentro de una VM o contenedor de Arch.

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

- La ISO usa la **squashfs de archiso como sistema a instalar** (Calamares la despliega con `unpackfs`). La imagen contiene los dos escritorios. Después de copiarla, Calamares retira los paquetes exclusivos del escritorio descartado y conserva las aplicaciones compartidas.
- Al arrancar, `goldarch-live-setup` localiza `airootfs.sfs` en la RAM o en el medio de arranque y crea el enlace `/run/goldarch/airootfs.sfs`. El lanzador comprueba la imagen con permisos de administrador para poder leer también las copias privadas de root.
- El usuario `live` se crea en la sesión live. El instalador copia la imagen base de la ISO y ejecuta `goldarch-postinstall` en el sistema instalado. El script elimina el autologin y el sudo sin contraseña de la sesión live, restaura el preset de mkinitcpio y bloquea la contraseña de root. Si falla un paso obligatorio, Calamares recibe el error. La desinstalación de Calamares se intenta durante la limpieza.

El particionado automático con LUKS queda deshabilitado hasta validar el arranque de la raíz cifrada. En UEFI, la instalación de GRUB usa su propia entrada y conserva el cargador de respaldo de la ESP.
- Brisa oscuro se configura en `/etc/xdg/kdeglobals`. Durante la compilación, un hook de Pacman instala `layout.js` como disposición inicial del tema y compila la preferencia oscura para GTK.

## Controlador NVIDIA

En el primer inicio del sistema instalado, GoldArch comprueba los dispositivos gráficos NVIDIA por PCI. Si reconoce un chip compatible, ofrece instalar el controlador abierto y pide autorización de administrador. Se necesita conexión porque el proceso actualiza el sistema e instala el driver con las cabeceras de Zen. Si la tarjeta es antigua o no se reconoce con seguridad, muestra el modelo y deja la elección del controlador al usuario.

## Atajos de teclado

| Atajo | Plasma | Hyprland |
| --- | --- | --- |
| Windows + E | Abrir Nautilus | Abrir Nautilus |
| Windows + Intro | Abrir Foot | Abrir Foot |
| Windows + Mayús + S | Seleccionar una región con Spectacle | Copiar una región al portapapeles |
| Windows + Mayús + Impr Pant | Seleccionar una región con Spectacle | — |

En Hyprland, **Windows + F** maximiza o restaura la ventana con la barra superior visible. **Windows + Mayús + F** alterna la pantalla completa de la ventana activa y oculta la barra superior al entrar. **F11** activa la pantalla completa en Brave. GoldArch desactiva el cambio automático a HDR (`cm_auto_hdr = 0`) para evitar que la imagen pierda color al entrar en pantalla completa.

**Windows + Espacio** abre el lanzador de Dux Shell, **Windows + M** abre el centro de control y **Windows + /** muestra la lista de atajos.

En Foot, **Ctrl+C** copia al portapapeles del sistema, **Ctrl+V** pega y **Ctrl+Shift+C** envía la interrupción de terminal.

## Personalizar

- **Nombre y branding:** `build.sh` (`iso_name`), `overlay/airootfs/etc/os-release`, `usr/share/calamares/branding/goldarch/`.
- **Paquetes:** `overlay/packages.x86_64` (obligatorios) y `overlay/packages.optional` (AUR opcionales).
- **ZRAM:** `overlay/airootfs/etc/systemd/zram-generator.conf`.
- **Inicio de sesión en Plasma:** SDDM usa [SilentSDDM](https://github.com/uiriansan/SilentSDDM) del AUR, con Ventura oscuro tanto en la portada del tema como al introducir la contraseña. La sesión live conserva el acceso automático, así que el tema se ve al cerrar sesión.
- **Fondos:** Ventura oscuro es el fondo inicial de la sesión live y de las nuevas cuentas. Gold Arch, con el logo reducido, está disponible en el selector de fondos de Plasma.
- **Dock y barra de Plasma:** `overlay/airootfs/usr/share/goldarch/layout.js`.
- **Hyprland:** `overlay/airootfs/etc/skel/.config/hypr/`. Dux Shell se instala desde los repositorios de Arch. Sus ajustes iniciales están en `/etc/skel/.config/dms/`; el fondo inicial se guarda en `/etc/skel/.local/state/dms/`. El tema GoldArch está en `/usr/share/goldarch/dux-goldarch.json`.
- **Pasos del instalador:** `overlay/airootfs/etc/calamares/settings.conf`.

## Pruebas pendientes

- Instalar junto a Windows y arrancar ambos sistemas desde GRUB en UEFI.
- Probar la próxima ISO completa con el lanzador corregido en modo de copia a RAM, la sugerencia de nombre de equipo y las nuevas variantes de Pamac. Comprobar la instalación y actualización de aplicaciones desde Flathub en ambos escritorios.
- Verificar las capturas en Plasma y el color al pulsar F11 en Brave en el monitor afectado.

## Paquetes AUR locales (`local-aur/`)

Si algún PKGBUILD del AUR no empaqueta bien en contenedor, puedes poner una copia corregida en
`local-aur/<nombre>/PKGBUILD`: `build-local-repo.sh` la usa en lugar del AUR. La receta local de Calamares habilita el módulo `packagechooser`. El script de contenedor reconstruye el repositorio local si su Calamares se compiló sin ese módulo.

- La ISO usa las recetas del AUR `libpamac-full`, `pamac-cli` y `pamac-all`. La biblioteca incluye Flatpak de serie. Snap es una dependencia de compilación y ejecución de esta variante. GoldArch deja `snapd.service` y `snapd.socket` enmascarados y la integración de Snap desactivada en Pamac.

## Si falla la construcción

- **`GPGME error: Inappropriate ioctl for device` y luego `missing required signature`:** `gpg` falla dentro del `pacstrap` de mkarchiso en el contenedor (no es un problema de descarga). El script pre-descarga y verifica todos los paquetes con reintentos y después deja que mkarchiso los instale sin repetir la verificación. Si prefieres exigirla otra vez: `GOLDARCH_STRICT_SIGS=1 sudo -E bash scripts/build-in-container.sh`. En un Arch real (VM) esto no ocurre.
- **`mount: ... permission denied` en `mkarchiso`:** ejecuta el script con `sudo` (Podman rootful) para que el contenedor pueda montar `/dev`.
- **Recompilar desde cero:** `sudo rm -rf work out repo build-aur` (conserva `local-aur/`).

- **El tema no se aplica o se ve distinto:** prueba con una cuenta nueva. Plasma conserva la disposición que ya tiene guardada cada usuario.
- **Un paquete opcional no compiló:** lo verás como `AVISO` en la salida de `build-local-repo.sh`. Puedes reintentar solo con `sudo rm -rf repo build-aur` y volver a lanzar el proceso, o dejar la ISO sin él.
- **Calamares no abre y muestra `libkpmcore.so… cannot open shared object file`:** reconstruye la ISO desde el código actualizado. El script de contenedor comprueba la versión de KPMcore y vuelve a compilar Calamares si se quedó desfasado al actualizar los índices de Arch. Si compilas directamente en Arch, actualiza el sistema y puedes reconstruir solo Calamares con `bash scripts/build-local-repo.sh calamares`.
- **Error de Calamares `Failed to load preset ... linux.preset`:** corregido con `etc/calamares/modules/initcpio.conf` (`kernel: linux-zen`).

## Menú de GRUB y pantalla de arranque

En las instalaciones nuevas, **GRUB usa Ventura oscuro** como fondo del menú gráfico. Calamares coloca la imagen en `/boot/grub/ventura.jpg` antes de generar la configuración de GRUB.

Después del menú, Plymouth muestra el logo de Gold Arch sobre negro en la ISO live y en las instalaciones nuevas. Pulsa **Esc** durante la pantalla gráfica para ver los mensajes de arranque. Para iniciar una vez en modo texto, puedes editar la entrada de arranque y quitar el parámetro `splash`.

## Inicio de sesión en Hyprland

Calamares activa Dux Greeter con greetd al elegir Hyprland. El bloqueo dentro
de la sesión lo sigue gestionando Dux Shell. El instalador prepara el enlace de
la cuenta inicial con el greeter usando la sincronización de perfiles de Dux.
Las imágenes nuevas en carpetas privadas pueden requerir renovar el acceso con
`dms-greeter sync --profile`. La ISO live y Plasma usan SilentSDDM.

Para cambiar el inicio de sesión en una instalación existente de Hyprland,
guarda tu trabajo y ejecuta estos comandos desde tu usuario normal:

```bash
pamac build dux-greeter-bin
dms-greeter enable --compositor hyprland
```

Reinicia para ver el nuevo inicio de sesión. Puedes ejecutar `dms-greeter sync`
si quieres aplicar al greeter el tema y el fondo de tu sesión.

## Actualizaciones de SilentSDDM

GoldArch instala `sddm-silent-theme` y su dependencia `redhat-fonts` desde el AUR al
construir la ISO. SDDM lee los ajustes de GoldArch en
`/usr/share/sddm/themes/silent/configs/default.conf.user`: ahí se elige Ventura
para la portada y la entrada de contraseña. El fondo y la configuración los
aporta la ISO por separado y quedan disponibles al actualizar el tema.

Para actualizar el tema y las fuentes, aplica las actualizaciones que ofrezca Pamac. El tema viene en la ISO, así que la conexión se necesita al construirla y al buscar actualizaciones, no al instalar GoldArch.

Si el sistema ya tiene instalado el antiguo `goldarch-silent-theme`, sal del
entorno gráfico o mantén abierta una consola de texto durante el cambio.
Comprueba con `pacman -Q goldarch-silent-theme` si usas ese paquete. Si aparece,
retíralo con `sudo pacman -R goldarch-silent-theme` e instala `sddm-silent-theme`
desde el AUR con Pamac o tu gestor de AUR. El fondo `ventura.jpg` y el archivo
`default.conf.user` se conservan al retirar el paquete anterior. Las versiones
más antiguas que copiaban Silent directamente desde la ISO requieren retirar
primero los archivos antiguos del tema que colisionen con el paquete del AUR.
