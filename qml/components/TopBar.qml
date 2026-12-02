import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Layouts

Rectangle {
    id: root
    height: 60
    color: "#9F9AA4"

    property string title: ""
    property bool showBackButton: true
    property var stackViewRef: null

    signal backButtonClicked()

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 16
        anchors.rightMargin: 16

        Button {
            visible: showBackButton
            text: "←"
            font.pixelSize: 20
            Material.background: "#9F9AA4"
            Material.foreground: "#FFFFFF"
            onClicked: {
                if (root.stackViewRef) {
                    root.stackViewRef.pop()
                }
                root.backButtonClicked()
            }
        }

        Text {
            text: root.title
            font.pixelSize: 20
            font.bold: true
            color: "#FFFFFF"
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
        }

        Item {
            Layout.preferredWidth: 40
        }
    }
}