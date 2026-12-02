import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Layouts
import BookReader 1.0

Rectangle {
    id: root
    color: "#FFFFFF"

    property string bookTitle: "Неизвестная книга"
    property var stackViewRef: null

    ColumnLayout {
        anchors.fill: parent

        TopBar {
            title: bookTitle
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
                padding: 24
                spacing: 20

                Rectangle {
                    width: 200
                    height: 280
                    radius: 8
                    color: "#CFD8D7"
                    anchors.horizontalCenter: parent.horizontalCenter

                    Text {
                        anchors.centerIn: parent
                        text: "Обложка"
                        color: "#9F9AA4"
                        font.pixelSize: 16
                    }
                }

                Text {
                    text: bookTitle
                    font.pixelSize: 24
                    font.bold: true
                    color: "#2C2C2C"
                    anchors.horizontalCenter: parent.horizontalCenter
                }

                Text {
                    text: "Автор"
                    font.pixelSize: 16
                    color: "#9F9AA4"
                    anchors.horizontalCenter: parent.horizontalCenter
                }

                Text {
                    width: parent.width
                    text: "Аннотация книги. Здесь будет описание сюжета, жанр и другая информация о произведении."
                    font.pixelSize: 14
                    color: "#2C2C2C"
                    wrapMode: Text.Wrap
                }

                Button {
                    width: parent.width
                    text: "Читать"
                    Material.background: "#B5C9C3"
                    Material.foreground: "#FFFFFF"
                    onClicked: {
                        if (root.stackViewRef) {
                            root.stackViewRef.push("qrc:/qt/qml/BookReader/qml/pages/ChapterReaderPage.qml", {
                                stackViewRef: root.stackViewRef
                            })
                        }
                    }
                }

                Button {
                    width: parent.width
                    text: "Навигация по главам"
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

                Button {
                    width: parent.width
                    text: "В избранное"
                    Material.background: "#CAB1BD"
                    Material.foreground: "#FFFFFF"
                    onClicked: {
                        if (root.stackViewRef) {
                            root.stackViewRef.push("qrc:/qt/qml/BookReader/qml/pages/FavoritesPage.qml", {
                                stackViewRef: root.stackViewRef
                            })
                        }
                    }
                }
            }
        }
    }
}