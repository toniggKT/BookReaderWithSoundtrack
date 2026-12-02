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
            title: "Авторизация"
            stackViewRef: root.stackViewRef
            Layout.fillWidth: true
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            Column {
                anchors.centerIn: parent
                width: 400
                spacing: 20

                TextField {
                    id: emailField
                    width: parent.width
                    placeholderText: "Email"
                    Material.background: "#CFD8D7"
                }

                TextField {
                    id: passwordField
                    width: parent.width
                    placeholderText: "Пароль"
                    echoMode: TextInput.Password
                    Material.background: "#CFD8D7"
                }

                Text {
                    id: errorText
                    width: parent.width
                    color: "red"
                    font.pixelSize: 12
                    visible: text.length > 0
                }

                Text {
                    id: successText
                    width: parent.width
                    color: "green"
                    font.pixelSize: 12
                    visible: text.length > 0
                }

                Button {
                    width: parent.width
                    text: "Войти"
                    Material.background: "#B5C9C3"
                    Material.foreground: "#FFFFFF"
                    enabled: !processing
                    onClicked: {
                        errorText.text = ""
                        successText.text = ""
                        processing = true
                        var ok = userManager.loginUser(emailField.text, passwordField.text)
                        processing = false
                        if (ok) {
                            successText.text = "Вход успешен! Возврат на главную..."
                            // Даём время увидеть сообщение и возвращаемся
                            timer.start()
                        } else {
                            errorText.text = "Неверный email или пароль"
                        }
                    }
                }

                Button {
                    width: parent.width
                    text: "Создать аккаунт"
                    Material.background: "#E7CFCD"
                    Material.foreground: "#2C2C2C"
                    enabled: !processing
                    onClicked: {
                        errorText.text = ""
                        successText.text = ""
                        processing = true
                        var ok = userManager.registerUser(emailField.text, passwordField.text)
                        processing = false
                        if (ok) {
                            successText.text = "Регистрация успешна! Возврат на главную..."
                            timer.start()
                        } else {
                            errorText.text = "Ошибка регистрации (возможно, email уже занят)"
                        }
                    }
                }
            }
        }
    }

    property bool processing: false

    Timer {
        id: timer
        interval: 800
        onTriggered: {
            if (root.stackViewRef) {
                root.stackViewRef.pop()
            }
        }
    }
}