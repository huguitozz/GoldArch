import QtQuick
import calamares.slideshow 1.0

Presentation {
    id: presentation

    component DesktopSlide: Slide {
        id: slide
        property string message

        Rectangle {
            anchors.fill: parent
            color: "#171515"
        }

        Image {
            anchors.fill: parent
            source: "desktop-preview.png"
            fillMode: Image.PreserveAspectCrop
            clip: true
            mipmap: true
            opacity: 0.88
        }

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: caption.implicitHeight + 72
            gradient: Gradient {
                GradientStop { position: 0.0; color: "transparent" }
                GradientStop { position: 0.55; color: "#d9141211" }
                GradientStop { position: 1.0; color: "#f211100f" }
            }
        }

        Text {
            id: caption
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.leftMargin: 24
            anchors.rightMargin: 24
            anchors.bottomMargin: 22
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            color: "#fff1bd"
            font.pixelSize: Math.min(24, Math.max(16, parent.width / 32))
            font.weight: Font.DemiBold
            text: slide.message
        }
    }

    Timer {
        interval: 6000
        running: presentation.activatedInCalamares
        repeat: true
        onTriggered: presentation.goToNextSlide()
    }

    DesktopSlide {
        message: "Instalando Gold Arch…"
    }
    DesktopSlide {
        message: "Preparando el kernel Zen, ZRAM y las herramientas de gaming."
    }
    DesktopSlide {
        message: "En portátiles, Gold Arch configura TLP para cuidar la batería."
    }
}
