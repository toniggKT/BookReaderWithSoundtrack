import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Layouts
import BookReader 1.0

ApplicationWindow {
    id: root
    visible: true
    width: 1024
    height: 768
    title: "BookReader with Soundtrack"

    Material.theme: Material.Light
    Material.primary: "#9F9AA4"
    Material.accent: "#B5C9C3"
    Material.background: "#FFFFFF"

    StackView {
        id: stackView
        anchors.fill: parent
        anchors.topMargin: 50
        initialItem: HomePage {
            stackViewRef: stackView
        }
    }

    AudioPlayerBar {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        z: 100
    }
}