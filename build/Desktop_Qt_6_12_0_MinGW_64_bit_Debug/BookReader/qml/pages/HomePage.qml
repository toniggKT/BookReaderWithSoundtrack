import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Layouts
import BookReader 1.0

Rectangle {
    id: root
    color: "#FFFFFF"

    property var stackViewRef: null

    Column {
        anchors.fill: parent

        Rectangle {
            width: parent.width
            height: 120
            color: "#9F9AA4"
            //не вошел
            ColumnLayout {
                anchors.fill: parent
                anchors.leftMargin: 16
                anchors.rightMargin: 16
                anchors.topMargin: 10
                anchors.bottomMargin: 10
                spacing: 10

                RowLayout {
                    Layout.fillWidth: true

                    Button {
                        visible: !userManager.isLoggedIn
                        text: "Войти"
                        Material.background: "#B5C9C3"
                        Material.foreground: "#FFFFFF"
                        Layout.alignment: Qt.AlignRight
                        onClicked: {
                            if (root.stackViewRef) {
                                root.stackViewRef.push("qrc:/qt/qml/BookReader/qml/pages/LoginPage.qml", {
                                    stackViewRef: root.stackViewRef
                                })
                            }
                        }
                    }

                    // Если пользователь вошёл
                    RowLayout {
                        visible: userManager.isLoggedIn
                        Layout.alignment: Qt.AlignRight
                        spacing: 10

                        Text {
                            text: "👤 " + userManager.currentEmail
                            font.pixelSize: 14
                            color: "#FFFFFF"
                            font.bold: true
                        }

                        Button {
                            text: "Профиль"
                            Material.background: "#B5C9C3"
                            Material.foreground: "#FFFFFF"
                            onClicked: {
                                if (root.stackViewRef) {
                                    root.stackViewRef.push("qrc:/qt/qml/BookReader/qml/pages/ProfilePage.qml", {
                                        stackViewRef: root.stackViewRef
                                    })
                                }
                            }
                        }

                        Button {
                            text: "Выйти"
                            Material.background: "#E7CFCD"
                            Material.foreground: "#2C2C2C"
                            onClicked: {
                                userManager.logout()
                                console.log("Пользователь вышел")
                            }
                        }
                    }
                }

                TextField {
                    id: searchField
                    placeholderText: "Поиск книг..."
                    Layout.fillWidth: true
                    Material.background: "#FFFFFF"
                }
            }
        }

        Flickable {
            id: flickable
            width: parent.width
            height: parent.height - 120
            contentHeight: contentColumn.height

            Column {
                id: contentColumn
                width: flickable.width
                padding: 16
                spacing: 24

                Text {
                    visible: userManager.isLoggedIn
                    text: "Привет, " + userManager.currentEmail + "!"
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

                Row {
                    spacing: 16
                    Repeater {
                        model: 5
                        BookCard {
                            bookTitle: "Книга " + (index + 1)
                            stackViewRef: root.stackViewRef
                        }
                    }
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
                        }
                    }
                }
            }
        }
    }

    Connections {
        target: userManager

        function onCurrentUserChanged() {
            console.log("Состояние пользователя изменилось. Вошёл:", userManager.isLoggedIn)
            root.visible = false
            root.visible = true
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