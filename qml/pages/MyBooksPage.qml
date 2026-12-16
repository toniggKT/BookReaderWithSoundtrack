import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Layouts
import BookReader 1.0

Rectangle {
    id: root
    color: "#FFFFFF"

    property var stackViewRef: null

    // Функция для создания и открытия BookCoverPage с передачей всех свойств до отображения
    function openBookCover(bookId, bookTitle, annotation, coverPath, authorId) {
        if (!root.stackViewRef)
            return

        var component = Qt.createComponent("qrc:/qt/qml/BookReader/qml/pages/BookCoverPage.qml")
        if (component.status === Component.Ready) {
            var page = component.createObject(root.stackViewRef, {
                stackViewRef: root.stackViewRef,
                bookId: model.bookId,
                bookTitle: model.title,
                annotation: model.annotation,
                coverPath: model.coverPath,
                authorId: model.authorId,
                authorEmail: model.authorEmail
            })
            if (page) {
                root.stackViewRef.push(page)
            } else {
                console.error("Не удалось создать BookCoverPage")
            }
        } else {
            console.error("Ошибка загрузки компонента BookCoverPage:", component.errorString())
        }
    }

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

                Repeater {
                    model: bookListModel
                    BookCard {
                        bookTitle: model.title
                        coverPath: model.coverPath
                        stackViewRef: root.stackViewRef
                        onClicked: {
                            root.openBookCover(
                                model.bookId,
                                model.title,
                                model.annotation,
                                model.coverPath,
                                model.authorId
                            )
                        }
                    }
                }

                Text {
                    visible: bookListModel.rowCount() === 0
                    text: "У вас пока нет книг. Создайте первую!"
                    font.pixelSize: 16
                    color: "#9F9AA4"
                    anchors.horizontalCenter: parent.horizontalCenter
                }
            }
        }
    }
}