import QtQuick
import QtQuick.Controls

Rectangle {
    id: root
    width: parent ? parent.width : 600
    height: textLabel.implicitHeight + 20
    color: "#FFFFFF"

    property string paragraphText: ""
    property int paragraphIndex: 0
    property bool isHighlighted: false

    Row {
        anchors.fill: parent
        anchors.leftMargin: 16
        anchors.rightMargin: 16
        spacing: 12

        Text {
            width: 40
            text: root.paragraphIndex.toString()
            font.pixelSize: 12
            color: "#9F9AA4"
            verticalAlignment: Text.AlignTop
        }

        Text {
            id: textLabel
            width: parent.width - 52
            text: root.paragraphText
            font.pixelSize: 14
            color: "#2C2C2C"
            wrapMode: Text.Wrap
        }
    }

    Rectangle {
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        width: 4
        color: root.isHighlighted ? "#B5C9C3" : "transparent"
    }
}