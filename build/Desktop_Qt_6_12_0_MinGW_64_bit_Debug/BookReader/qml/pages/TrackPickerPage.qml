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
            title: "Добавить саундтрек"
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
                spacing: 16

                Text {
                    text: "Выберите диапазон абзацев"
                    font.pixelSize: 16
                    font.bold: true
                    color: "#2C2C2C"
                }

                Button {
                    text: "Загрузить из скачанных"
                    Material.background: "#B5C9C3"
                    Material.foreground: "#FFFFFF"
                }

                Repeater {
                    model: 20
                    ParagraphDelegate {
                        paragraphText: "Абзац " + (index + 1)
                        paragraphIndex: index + 1
                        isHighlighted: index >= 2 && index <= 5
                    }
                }

                Text {
                    text: "Выбрано: абзацы 3-6"
                    font.pixelSize: 14
                    color: "#9F9AA4"
                }
            }
        }
    }
}