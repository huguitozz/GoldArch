// Disposición inicial de Plasma con Brisa oscuro.
var barra = new Panel();
barra.location = "top";
barra.height = 36;
barra.lengthMode = "fill";
barra.floating = false;
barra.addWidget("org.kde.plasma.kickoff");
barra.addWidget("org.kde.plasma.panelspacer");
barra.addWidget("org.kde.plasma.systemtray");
barra.addWidget("org.kde.plasma.digitalclock");

var dock = new Panel();
dock.location = "bottom";
dock.height = 52;
dock.alignment = "center";
dock.lengthMode = "fit";
dock.floating = true;
dock.opacity = "translucent";
dock.hiding = "dodgewindows";

var tareas = dock.addWidget("org.kde.plasma.icontasks");
tareas.currentConfigGroup = ["General"];
tareas.writeConfig("launchers", [
    "applications:org.gnome.Nautilus.desktop",
    "applications:brave-browser.desktop",
    "applications:kitty.desktop",
    "applications:steam.desktop",
    "applications:systemsettings.desktop"
]);

// Fondo inicial de los escritorios nuevos, tanto live como instalados.
var escritorios = desktops();
for (var i = 0; i < escritorios.length; i++) {
    var escritorio = escritorios[i];
    escritorio.wallpaperPlugin = "org.kde.image";
    escritorio.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    escritorio.writeConfig("Image", "file:///usr/share/wallpapers/VenturaDark/contents/images/2048x1152.jpg");
}
