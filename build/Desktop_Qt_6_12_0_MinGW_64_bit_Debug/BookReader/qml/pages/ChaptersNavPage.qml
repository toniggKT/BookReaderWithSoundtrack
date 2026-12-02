import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Layouts
import BookReader 1.0

Rectangle {
    id: root
    color: "#FFFFFF"

    property var stackViewRef: null

    ColumnLayout {
        anchors.fill: parent

        TopBar {
            title: "Главы"
            stackViewRef: root.stackViewRef
            Layout.fillWidth: true
        }

        Flickable {
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentHeight: contentColumn.height

            Column {
                id: contentColumn
                width: parent.width
                padding: 16
                spacing: 12

                Repeater {
                    model: 10
                    Rectangle {
                        width: parent.width
                        height: 60
                        radius: 8
                        color: "#CFD8D7"

                        Text {
                            anchors.centerIn: parent
                            text: "Глава " + (index + 1)
                            font.pixelSize: 16
                            color: "#2C2C2C"
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (root.stackViewRef) {
                                    root.stackViewRef.push("qrc:/qt/qml/BookReader/qml/pages/ChapterReaderPage.qml", {
                                        stackViewRef: root.stackViewRef
                                    })
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}