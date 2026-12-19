import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Layouts
import QtQuick.Dialogs
import BookReader 1.0

Rectangle {
    id: root
    color: "#FFFFFF"

    property var stackViewRef: null
    property int paragraphId: -1
    property int chapterId: -1
    property string selectedTrackPath: ""

    ColumnLayout {
        anchors.fill: parent

        TopBar {
            title: "Выбор саундтрека"
            stackViewRef: root.stackViewRef
            Layout.fillWidth: true
        }

        Flickable {
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentHeight: contentColumn.height

            Column {
                id: contentColumn
                width: Math.min(parent.width, 600)
                anchors.horizontalCenter: parent.horizontalCenter
                padding: 24
                spacing: 20

                Text {
                    text: "Выберите аудиофайл для абзаца"
                    font.pixelSize: 18
                    font.bold: true
                    color: "#2C2C2C"
                    anchors.horizontalCenter: parent.horizontalCenter
                }

                Text {
                    text: "Поддерживаемые форматы: " + trackValidator.getSupportedFormats()
                    font.pixelSize: 12
                    color: "#9F9AA4"
                    anchors.horizontalCenter: parent.horizontalCenter
                    wrapMode: Text.Wrap
                }

                Button {
                    text: "🎵 Выбрать аудиофайл"
                    Material.background: "#B5C9C3"
                    Material.foreground: "#FFFFFF"
                    Layout.fillWidth: true
                    font.pixelSize: 14
                    onClicked: audioDialog.open()
                }

                // Предпросмотр выбранного трека
                Rectangle {
                    visible: root.selectedTrackPath.length > 0
                    width: parent.width
                    height: 80
                    radius: 8
                    color: "#F5F5F5"

                    Column {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 8

                        Text {
                            text: "Выбранный трек:"
                            font.pixelSize: 12
                            color: "#9F9AA4"
                        }

                        Text {
                            text: root.selectedTrackPath
                            font.pixelSize: 12
                            color: "#2C2C2C"
                            elide: Text.ElideMiddle
                            width: parent.width
                        }

                        Row {
                            spacing: 8

                            Button {
                                text: "▶ Воспроизвести"
                                Material.background: "#B5C9C3"
                                Material.foreground: "#FFFFFF"
                                onClicked: audioManager.play(root.selectedTrackPath)
                            }

                            Button {
                                text: "■ Остановить"
                                Material.background: "#E7CFCD"
                                Material.foreground: "#2C2C2C"
                                onClicked: audioManager.stop()
                            }
                        }
                    }
                }

                Button {
                    text: "Сохранить саундтрек"
                    Material.background: "#B5C9C3"
                    Material.foreground: "#FFFFFF"
                    Layout.fillWidth: true
                    font.pixelSize: 14
                    enabled: root.selectedTrackPath.length > 0
                    onClicked: {
                        console.log("Сохранение саундтрека для абзаца:", root.paragraphId)
                        console.log("Путь к треку:", root.selectedTrackPath)

                        // TODO: вызов метода сохранения в БД
                        successText.text = "Саундтрек сохранен!"
                        successText.visible = true
                        timer.start()
                    }
                }

                Text {
                    id: successText
                    visible: false
                    text: ""
                    font.pixelSize: 14
                    color: "#B5C9C3"
                    font.bold: true
                    anchors.horizontalCenter: parent.horizontalCenter
                }

                Text {
                    id: errorText
                    visible: false
                    text: ""
                    font.pixelSize: 14
                    color: "red"
                    anchors.horizontalCenter: parent.horizontalCenter
                    wrapMode: Text.Wrap
                    width: parent.width
                }

                Item { width: 1; height: 40 }
            }
        }
    }

    FileDialog {
        id: audioDialog
        title: "Выберите аудиофайл"
        nameFilters: [
            "Аудиофайлы (*.mp3 *.wav *.ogg *.flac *.aac *.m4a)",
            "Все файлы (*)"
        ]
        fileMode: FileDialog.OpenFile

        onAccepted: {
            var filePath = selectedFile.toString()
            if (filePath.startsWith("file:///")) {
                filePath = filePath.substring(8)
                filePath = decodeURIComponent(filePath)
            }

            // Валидация файла
            if (trackValidator.isValidAudioFile(filePath)) {
                root.selectedTrackPath = filePath
                console.log("Аудиофайл выбран:", filePath)
                errorText.visible = false
            } else {
                errorText.text = "Неподдерживаемый формат или файл слишком большой"
                errorText.visible = true
            }
        }
    }

    Timer {
        id: timer
        interval: 1500
        onTriggered: {
            if (root.stackViewRef) {
                root.stackViewRef.pop()
            }
        }
    }
}