import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Layouts
import BookReader 1.0

Rectangle {
    id: root
    color: "#FFFFFF"

    property var stackViewRef: StackView.view

    StackView.onActivated: {
            bookListModel.loadAllBooks()
    }

    Component.onCompleted: {
            bookListModel.loadAllBooks()
    }

    function openBookCover(bookId, bookTitle, annotation, coverPath, authorId, authorEmail) {
        if (!root.stackViewRef)
            return
        var component = Qt.createComponent("qrc:/qt/qml/BookReader/qml/pages/BookCoverPage.qml")
        if (component.status === Component.Ready) {
            var page = component.createObject(root.stackViewRef, {
                stackViewRef: root.stackViewRef,
                bookId: bookId,
                bookTitle: bookTitle,
                annotation: annotation,
                coverPath: coverPath,
                authorId: authorId,
                authorEmail: authorEmail || ""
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

    Column {
        anchors.fill: parent

        Rectangle {
            width: parent.width
            height: 130
            color: "#9F9AA4"

            ColumnLayout {
                anchors.fill: parent
                anchors.leftMargin: 16
                anchors.rightMargin: 16
                anchors.topMargin: 10
                anchors.bottomMargin: 10
                spacing: 8

                RowLayout {
                    Layout.fillWidth: true

                    Button {
                        visible: !userManager.isLoggedIn
                        text: "Войти"
                        Material.background: "#B5C9C3"
                        Material.foreground: "#FFFFFF"
                        font.pixelSize: 14
                        Layout.alignment: Qt.AlignRight

                        onClicked: {
                            if (root.stackViewRef) {
                                root.stackViewRef.push(
                                    "qrc:/qt/qml/BookReader/qml/pages/LoginPage.qml",
                                    { stackViewRef: root.stackViewRef }
                                )
                            }
                        }
                    }

                    RowLayout {
                        visible: userManager.isLoggedIn
                        Layout.alignment: Qt.AlignRight
                        spacing: 10

                        Text {
                            text: "--" + userManager.currentEmail
                            font.pixelSize: 14
                            color: "#FFFFFF"
                            font.bold: true
                        }

                        Button {
                            text: "Профиль"
                            Material.background: "#B5C9C3"
                            Material.foreground: "#FFFFFF"
                            font.pixelSize: 14
                            onClicked: {
                                if (root.stackViewRef) {
                                    root.stackViewRef.push(
                                        "qrc:/qt/qml/BookReader/qml/pages/ProfilePage.qml",
                                        { stackViewRef: root.stackViewRef }
                                    )
                                }
                            }
                        }

                        Button {
                            text: "Выйти"
                            Material.background: "#E7CFCD"
                            Material.foreground: "#2C2C2C"
                            font.pixelSize: 14
                            onClicked: {
                                userManager.logout()
                                console.log("Пользователь вышел из системы")
                            }
                        }
                    }
                }

                TextField {
                    id: searchField
                    placeholderText: "Поиск книг..."
                    Layout.fillWidth: true
                    Material.background: "#FFFFFF"
                    font.pixelSize: 14
                }
            }
        }

        Flickable {
            id: flickable
            width: parent.width
            height: parent.height - 130
            contentHeight: contentColumn.height
            clip: true

            Column {
                id: contentColumn
                width: flickable.width
                padding: 20
                spacing: 24

                Text {
                    visible: userManager.isLoggedIn
                    text: "Добро пожаловать, " + userManager.currentEmail + "!"
                    font.pixelSize: 22
                    font.bold: true
                    color: "#B5C9C3"
                }

                Text {
                    text: "Недавно обновленные"
                    font.pixelSize: 20
                    font.bold: true
                    color: "#2C2C2C"
                }

                Repeater {
                    model: bookListModel
                    BookCard {
                        bookTitle: model.title
                        coverPath: model.coverPath
                        stackViewRef: root.stackViewRef
                        onClicked: {
                            console.log("Клик по книге:", model.title, "ID:", model.bookId)
                            root.openBookCover(
                                model.bookId,
                                model.title,
                                model.annotation,
                                model.coverPath,
                                model.authorId,
                                model.authorEmail
                            )
                        }
                    }
                }

                // Сообщение если книг нет
                Text {
                    visible: bookListModel.rowCount() === 0
                    text: "Пока нет книг. Будь первым автором!"
                    font.pixelSize: 16
                    color: "#9F9AA4"
                    anchors.horizontalCenter: parent.horizontalCenter
                }

                Text {
                    text: "Подборка любимых"
                    font.pixelSize: 20
                    font.bold: true
                    color: "#2C2C2C"
                }

                Row {
                    spacing: 16

                    Repeater {
                        model: 5

                        BookCard {
                            bookTitle: "Любимая " + (index + 1)
                            stackViewRef: root.stackViewRef

                            onClicked: {
                                root.openBookCover(-1, bookTitle, "", "", -1)
                            }
                        }
                    }
                }

                Item {
                    width: 1
                    height: 40
                }
            }
        }
    }

    // Отслеживание изменений авторизации
    Connections {
        target: userManager

        function onCurrentUserChanged() {
            console.log("Состояние пользователя изменилось. Вошёл:", userManager.isLoggedIn)
        }

        function onLoginSuccess() {
            console.log("Вход успешен! Email:", userManager.currentEmail)
        }

        function onLoginFailed(error) {
            console.log("Ошибка входа:", error)
        }

        function onRegistrationSuccess() {
            console.log("Регистрация успешна! Email:", userManager.currentEmail)
        }

        function onRegistrationFailed(error) {
            console.log("Ошибка регистрации:", error)
        }
    }
}