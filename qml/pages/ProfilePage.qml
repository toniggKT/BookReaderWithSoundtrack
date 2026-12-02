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
            title: "Профиль"
            stackViewRef: root.stackViewRef
            Layout.fillWidth: true
        }

        Flickable {
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentHeight: contentColumn.height

            Column {
                id: contentColumn
                width: Math.min(parent.width, 500)
                anchors.horizontalCenter: parent.horizontalCenter
                padding: 24
                spacing: 20

                Rectangle {
                    width: 120
                    height: 120
                    radius: 60
                    color: "#CFD8D7"
                    anchors.horizontalCenter: parent.horizontalCenter

                    Text {
                        anchors.centerIn: parent
                        text: "Аватар"
                        color: "#9F9AA4"
                    }
                }

                TextArea {
                    id: aboutField
                    width: parent.width
                    placeholderText: "О себе..."
                    Material.background: "#CFD8D7"
                    text: userManager.currentAbout
                }

                Button {
                    width: parent.width
                    text: "Сохранить"
                    Material.background: "#B5C9C3"
                    Material.foreground: "#FFFFFF"
                    onClicked: {
                        userManager.updateProfile("", aboutField.text)
                        console.log("Профиль обновлен")
                    }
                }

                // Кнопки навигации
                Button {
                    width: parent.width
                    text: "Созданные книги"
                    Material.background: "#B5C9C3"
                    Material.foreground: "#FFFFFF"
                    onClicked: {
                        if (root.stackViewRef) {
                            root.stackViewRef.push("qrc:/qt/qml/BookReader/qml/pages/MyBooksPage.qml", {
                                stackViewRef: root.stackViewRef
                            })
                        }
                    }
                }

                Button {
                    width: parent.width
                    text: "Закладки"
                    Material.background: "#E7CFCD"
                    Material.foreground: "#2C2C2C"
                    onClicked: {
                        if (root.stackViewRef) {
                            root.stackViewRef.push("qrc:/qt/qml/BookReader/qml/pages/FavoritesPage.qml", {
                                stackViewRef: root.stackViewRef
                            })
                        }
                    }
                }

                Button {
                    width: parent.width
                    text: "Настройки"
                    Material.background: "#CAB1BD"
                    Material.foreground: "#FFFFFF"
                    onClicked: {
                        settingsDialog.open()
                    }
                }
            }
        }
    }

    Dialog {
        id: settingsDialog
        anchors.centerIn: parent
        width: 400
        height: 300
        title: "Настройки"

        Column {
            anchors.fill: parent
            spacing: 16

            Text {
                text: "Здесь будут настройки приложения"
                font.pixelSize: 16
                anchors.horizontalCenter: parent.horizontalCenter
            }

            Button {
                text: "Закрыть"
                anchors.horizontalCenter: parent.horizontalCenter
                onClicked: settingsDialog.close()
            }
        }
    }
}