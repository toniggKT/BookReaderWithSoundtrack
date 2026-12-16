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
    property var loadedChapters: []
    property int bookId: -1
    property int chapterNumber: 1

    ColumnLayout {
        anchors.fill: parent

        TopBar {
            title: "Добавить главу " + root.chapterNumber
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

                // Поле для номера главы
                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        text: "Номер главы:"
                        font.pixelSize: 14
                        color: "#2C2C2C"
                    }

                    SpinBox {
                        id: chapterSpinBox
                        from: 1
                        to: 100
                        value: root.chapterNumber
                        Layout.preferredWidth: 100

                        onValueChanged: {
                            root.chapterNumber = value
                        }
                    }

                    Text {
                        text: "Название главы:"
                        font.pixelSize: 14
                        color: "#2C2C2C"
                    }

                    TextField {
                        id: chapterTitleField
                        placeholderText: "Глава " + root.chapterNumber
                        Layout.fillWidth: true
                        Material.background: "#CFD8D7"
                    }
                }

                Button {
                    text: "Загрузить текст из файла"
                    Material.background: "#B5C9C3"
                    Material.foreground: "#FFFFFF"
                    onClicked: fileDialog.open()
                }

                Text {
                    visible: loadedChapters.length > 0 && loadedChapters[0] !== undefined
                    text: "Загружено абзацев: " + loadedChapters[0].paragraphs.length
                    font.pixelSize: 14
                    color: "#9F9AA4"
                }

                Repeater {
                    model: loadedChapters.length > 0 && loadedChapters[0] !== undefined
                           ? loadedChapters[0].paragraphs
                           : []

                    ParagraphDelegate {
                        paragraphText: modelData.text
                        paragraphIndex: modelData.orderIndex
                    }
                }

                Button {
                    text: "Сохранить главу"
                    Material.background: "#B5C9C3"
                    Material.foreground: "#FFFFFF"
                    enabled: loadedChapters.length > 0 && root.bookId > 0

                    onClicked: {
                        console.log("Сохранение/Обновление главы " + root.chapterNumber + "...")

                        var paragraphsData = loadedChapters[0].paragraphs

                        // Вызываем новый метод, который умеет и создавать, и заменять
                        var success = bookParser.saveOrUpdateChapter(
                            root.bookId,
                            chapterTitleField.text,
                            root.chapterNumber,
                            paragraphsData
                        )

                        if (success) {
                            console.log("Глава успешно сохранена/обновлена!")
                            successText.text = "Глава " + root.chapterNumber + " сохранена!"
                            successText.visible = true

                            // Обновляем список глав на странице навигации (если она открыта)
                            // chapterListModel.loadByBookId(root.bookId)

                            timer.start()
                        } else {
                            console.log("Ошибка:", bookParser.lastError())
                            errorText.text = "Ошибка: " + bookParser.lastError()
                            errorText.visible = true
                        }
                    }
                }

                Text {
                    id: errorText
                    visible: false
                    text: ""
                    font.pixelSize: 14
                    color: "red"
                    anchors.horizontalCenter: parent.horizontalCenter
                    wrapMode: Text.Wrap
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
            }
        }
    }

    FileDialog {
        id: fileDialog
        title: "Выберите файл главы"
        nameFilters: [
            "Текстовые файлы (*.txt)",
            "FB2 файлы (*.fb2)",
            "Все файлы (*)"
        ]
        fileMode: FileDialog.OpenFile

        onAccepted: {
            var filePath = selectedFile

            if (filePath.toString().startsWith("file:///")) {
                filePath = filePath.toString().substring(8)
                filePath = decodeURIComponent(filePath)
            }

            console.log("Выбран файл:", filePath)
            loadFile(filePath)
        }

        onRejected: {
            console.log("Выбор файла отменён")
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

    function loadFile(filePath) {
        console.log("Загрузка файла:", filePath)

        var chapters = bookParser.parseFile(filePath)

        if (chapters.length > 0) {
            loadedChapters = chapters
            console.log("Файл успешно загружен. Абзацев:", chapters[0].paragraphs.length)
        } else {
            console.log("Ошибка загрузки файла:", bookParser.lastError())
        }
    }
}