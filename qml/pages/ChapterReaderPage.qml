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
            title: "Глава 1"
            stackViewRef: root.stackViewRef
            z:11
            Layout.fillWidth: true
        }

        Rectangle {
            width: parent.width
            height: 50
            color: "#CAB1BD"
            z: 10
            Layout.fillWidth: true


            Row {
                anchors.centerIn: parent
                spacing: 20

                Button {
                    text: "▶"
                    font.pixelSize: 18
                    Material.background: "#B5C9C3"
                    Material.foreground: "#FFFFFF"
                }

                Button {
                    text: "■"
                    font.pixelSize: 18
                    Material.background: "#E7CFCD"
                    Material.foreground: "#2C2C2C"
                }

                Text {
                    text: "Авто"
                    font.pixelSize: 14
                    color: "#FFFFFF"
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
        }

        Flickable {
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentHeight: textContent.height

            Column {
                id: textContent
                width: parent.width
                padding: 24
                spacing: 16

                Repeater {
                    model: 20
                    ParagraphDelegate {
                        paragraphText: "Это текст абзаца номер " + (index + 1) + ". Здесь будет содержимое книги, которое читает пользователь."
                        paragraphIndex: index + 1
                    }
                }
            }
        }

        Rectangle {
            width: parent.width
            height: 60
            color: "#9F9AA4"
            Layout.fillWidth: true

            Row {
                anchors.centerIn: parent
                spacing: 40

                Button {
                    text: "← Назад"
                    Material.background: "#CFD8D7"
                    Material.foreground: "#2C2C2C"
                }

                Button {
                    text: "Вперед →"
                    Material.background: "#B5C9C3"
                    Material.foreground: "#FFFFFF"
                }
            }
        }
    }
}