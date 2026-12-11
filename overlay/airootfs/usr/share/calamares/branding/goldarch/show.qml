import QtQuick
import io.calamares.core 1.0

Rectangle {
    id: presentation
    color: "#17191d"
    property bool activatedInCalamares: false
    property int page: 0
    property string desktop: "plasma"
    readonly property var messages: [
        "Instalando Gold Arch…",
        "Preparando el kernel Zen, ZRAM y las herramientas de gaming.",
        "En portátiles, Gold Arch configura TLP para cuidar la batería."
    ]

    function onActivate() {
        page = 0
        desktop = Global.value("packagechooser_packagechooser") || "plasma"
    }
    function onLeave() { page = 0 }

    Timer {
        interval: 6000
        repeat: true
        running: presentation.activatedInCalamares
        onTriggered: presentation.page = (presentation.page + 1) % (2 * presentation.messages.length)
    }

    Rectangle {
        id: frame
        anchors.fill: parent
        anchors.margins: Math.max(12, Math.min(20, presentation.width * 0.025))
        color: "#101115"
        radius: 8

        Image {
            anchors.fill: parent
            anchors.margins: 1
            source: presentation.desktop === "hyprland" ||
                    (presentation.desktop === "both" && presentation.page % 2 === 1)
                    ? "hyprland-preview.jpg" : "desktop-preview.png"
            fillMode: Image.PreserveAspectCrop
            clip: true
            mipmap: true
            opacity: 0.88
        }

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: Math.min(parent.height, caption.implicitHeight + 112)
            gradient: Gradient {
                GradientStop { position: 0.0; color: "transparent" }
                GradientStop { position: 0.68; color: "#e6101115" }
                GradientStop { position: 1.0; color: "#fa101115" }
            }
        }

        Rectangle {
            anchors.bottom: caption.top
            anchors.bottomMargin: 12
            anchors.horizontalCenter: parent.horizontalCenter
            width: 34
            height: 3
            radius: 1.5
            color: "#eeb649"
        }

        Text {
            id: caption
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.leftMargin: 24
            anchors.rightMargin: 24
            anchors.bottomMargin: 26
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            color: "#fff3d4"
            font.pixelSize: Math.min(25, Math.max(16, presentation.width / 32))
            font.weight: Font.DemiBold
            text: presentation.messages[presentation.page % presentation.messages.length]
        }
    }
}
