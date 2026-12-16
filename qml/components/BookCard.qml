import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material

Rectangle {
    id: root
    width: 160
    height: 220
    radius: 8
    color: "#CFD8D7"

    property string bookTitle: "Название книги"
    property string coverPath: ""
    property var stackViewRef: null

    signal clicked()

    Column {
        anchors.fill: parent
        anchors.margins: 8
        spacing: 8

        // Обложка: показываем изображение, если coverPath задан
        Rectangle {
            width: parent.width
            height: 140
            radius: 6
            color: "#B5C9C3"

            Image {
                anchors.fill: parent
                anchors.margins: 4
                fillMode: Image.PreserveAspectCrop
                visible: root.coverPath.length > 0
                source: root.coverPath.length > 0 ? "file:///" + root.coverPath : ""
            }

            Text {
                anchors.centerIn: parent
                text: "Обложка"
                color: "#FFFFFF"
                font.pixelSize: 14
                visible: root.coverPath.length === 0
            }
        }

        Text {
            width: parent.width
            height: 50
            text: root.bookTitle
            font.pixelSize: 12
            font.bold: true
            color: "#2C2C2C"
            wrapMode: Text.Wrap
            maximumLineCount: 2
            elide: Text.ElideRight
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            root.clicked()
        }
    }
}