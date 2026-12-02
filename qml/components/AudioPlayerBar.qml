import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material

Rectangle {
    id: root
    height: 50
    color: "#CAB1BD"
    visible: false

    Row {
        anchors.centerIn: parent
        spacing: 20

        Button {
            text: "▶"
            font.pixelSize: 18
            Material.background: "#B5C9C3"
            Material.foreground: "#FFFFFF"
            onClicked: console.log("Play/Pause")
        }

        Button {
            text: "■"
            font.pixelSize: 18
            Material.background: "#E7CFCD"
            Material.foreground: "#2C2C2C"
            onClicked: console.log("Stop")
        }
    }
}