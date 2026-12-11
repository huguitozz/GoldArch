#!/usr/bin/env bash
# Instala la disposición inicial de Plasma en el tema Brisa oscuro.
set -euo pipefail

layout_dir=/usr/share/plasma/look-and-feel/org.kde.breezedark.desktop/contents/layouts
install -Dm0644 /usr/share/goldarch/layout.js "$layout_dir/org.kde.plasma.desktop-layout.js"

# Compila también la preferencia oscura que leen GTK y los portales.
glib-compile-schemas /usr/share/glib-2.0/schemas

# Este script solo se necesita durante la construcción de la ISO.
rm -- /root/goldarch-desktop-defaults.sh
