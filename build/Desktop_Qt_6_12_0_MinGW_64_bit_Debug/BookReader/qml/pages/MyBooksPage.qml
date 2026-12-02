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
            title: "Свои книги"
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

                Row {
                    spacing: 12

                    Button {
                        text: "Добавить книгу"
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
                }

                Repeater {
                    model: 5
                    BookCard {
                        bookTitle: "Моя книга " + (index + 1)
                        stackViewRef: root.stackViewRef
                    }
                }
            }
        }
    }
}