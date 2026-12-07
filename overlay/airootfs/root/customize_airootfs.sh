#!/usr/bin/env bash
# Instala la disposición inicial de Plasma en el tema Brisa oscuro.
set -euo pipefail

layout_dir=/usr/share/plasma/look-and-feel/org.kde.breezedark.desktop/contents/layouts
install -Dm0644 /usr/share/goldarch/layout.js "$layout_dir/org.kde.plasma.desktop-layout.js"
