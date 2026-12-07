import QtQuick
import calamares.slideshow 1.0

Presentation {
    id: presentation

    Timer {
        interval: 6000
        running: presentation.activatedInCalamares
        repeat: true
        onTriggered: presentation.goToNextSlide()
    }

    Slide {
        Rectangle { anchors.fill: parent; color: "#1d1d1f" }
        Text {
            anchors.centerIn: parent
            horizontalAlignment: Text.AlignHCenter
            color: "#f5d77a"
            font.pixelSize: 26
            text: "Instalando Gold Arch…\nUn Arch pulido, rápido y minimalista."
        }
    }
    Slide {
        Rectangle { anchors.fill: parent; color: "#1d1d1f" }
        Text {
            anchors.centerIn: parent
            horizontalAlignment: Text.AlignHCenter
            color: "#f5d77a"
            font.pixelSize: 26
            text: "ZRAM, kernel zen y ajustes de gaming\nlistos desde el primer arranque."
        }
    }
    Slide {
        Rectangle { anchors.fill: parent; color: "#1d1d1f" }
        Text {
            anchors.centerIn: parent
            horizontalAlignment: Text.AlignHCenter
            color: "#f5d77a"
            font.pixelSize: 26
            text: "¿Portátil? TLP cuidará tu batería.\nLo configuramos automáticamente."
        }
    }
}
