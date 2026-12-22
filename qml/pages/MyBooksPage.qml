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
            clip: true

            Column {
                id: contentColumn
                width: Math.min(parent.width, 800)
                anchors.horizontalCenter: parent.horizontalCenter
                padding: 16
                spacing: 16

                Button {
                    text: "Добавить книгу"
                    Material.background: "#B5C9C3"
                    Material.foreground: "#FFFFFF"
                    onClicked: {
                        if (root.stackViewRef) {
                            root.stackViewRef.push(
                                "qrc:/qt/qml/BookReader/qml/pages/BookCreationPage.qml",
                                { stackViewRef: root.stackViewRef }
                            )
                        }
                    }
                }

                Text {
                    visible: bookListModel.rowCount() === 0
                    text: "У вас пока нет книг. Нажмите 'Добавить книгу', чтобы создать первую."
                    font.pixelSize: 16
                    color: "#9F9AA4"
                    anchors.horizontalCenter: parent.horizontalCenter
                    wrapMode: Text.Wrap
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                }

                Repeater {
                    model: bookListModel

                    Rectangle {
                        width: 160
                        height: 220
                        radius: 8
                        color: "#CFD8D7"

                        Column {
                            anchors.fill: parent
                            anchors.margins: 8
                            spacing: 8

                            Rectangle {
                                width: parent.width
                                height: 140
                                radius: 6
                                color: "#B5C9C3"

                                Image {
                                    anchors.fill: parent
                                    anchors.margins: 4
                                    fillMode: Image.PreserveAspectCrop
                                    visible: model.coverPath.length > 0
                                    source: model.coverPath.length > 0 ? "file:///" + model.coverPath : ""
                                }

                                Text {
                                    anchors.centerIn: parent
                                    text: "Обложка"
                                    color: "#FFFFFF"
                                    font.pixelSize: 14
                                    visible: model.coverPath.length === 0
                                }
                            }

                            Text {
                                width: parent.width
                                height: 50
                                text: model.title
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
                                if (root.stackViewRef) {
                                    root.stackViewRef.push(
                                        "qrc:/qt/qml/BookReader/qml/pages/BookCoverPage.qml",
                                        {
                                            stackViewRef: root.stackViewRef,
                                            bookId: model.bookId,
                                            bookTitle: model.title,
                                            annotation: model.annotation,
                                            coverPath: model.coverPath,
                                            authorId: model.authorId,
                                            authorEmail: model.authorEmail
                                        }
                                    )
                                }
                            }
                        }
                    }
                }

                Item { width: 1; height: 40 }
            }
        }
    }

    Component.onCompleted: {
        if (userManager.isLoggedIn && userManager.currentUserId > 0) {
            bookListModel.loadByAuthorId(userManager.currentUserId)
        } else {
            console.log("Пользователь не авторизован")
        }
    }
}