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
            title: "Редактор главы"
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

                Button {
                    text: "Загрузить текст"
                    Material.background: "#B5C9C3"
                    Material.foreground: "#FFFFFF"
                }

                Button {
                    text: "Добавить саундтрек"
                    Material.background: "#E7CFCD"
                    Material.foreground: "#2C2C2C"
                    onClicked: {
                        if (root.stackViewRef) {
                            root.stackViewRef.push("qrc:/qt/qml/BookReader/qml/pages/TrackPickerPage.qml", {
                                stackViewRef: root.stackViewRef
                            })
                        }
                    }
                }

                Repeater {
                    model: 20
                    ParagraphDelegate {
                        paragraphText: "Абзац " + (index + 1)
                        paragraphIndex: index + 1
                    }
                }

                Button {
                    text: "Сохранить изменения"
                    Material.background: "#B5C9C3"
                    Material.foreground: "#FFFFFF"
                }

                Button {
                    text: "Опубликовать"
                    Material.background: "#CAB1BD"
                    Material.foreground: "#FFFFFF"
                }
            }
        }
    }
}