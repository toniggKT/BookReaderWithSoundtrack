import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Layouts
import BookReader 1.0

//неиспользуемая заглушка

Rectangle {
    id: root
    color: "#FFFFFF"

    property var stackViewRef: null

    ColumnLayout {
        anchors.fill: parent

        TopBar {
            title: "Глава 1 (Автор)"
            stackViewRef: root.stackViewRef
            Layout.fillWidth: true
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
                        paragraphText: "Текст абзаца " + (index + 1)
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
                spacing: 20

                Button {
                    text: "Редактировать"
                    Material.background: "#B5C9C3"
                    Material.foreground: "#FFFFFF"
                    onClicked: {
                        if (root.stackViewRef) {
                            root.stackViewRef.push("qrc:/qt/qml/BookReader/qml/pages/ChapterEditorPage.qml", {
                                stackViewRef: root.stackViewRef
                            })
                        }
                    }
                }

                Button {
                    text: "Навигация"
                    Material.background: "#E7CFCD"
                    Material.foreground: "#2C2C2C"
                    onClicked: {
                        if (root.stackViewRef) {
                            root.stackViewRef.push("qrc:/qt/qml/BookReader/qml/pages/ChaptersNavPage.qml", {
                                stackViewRef: root.stackViewRef
                            })
                        }
                    }
                }
            }
        }
    }
}