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
    property string coverPath: ""

    ColumnLayout {
        anchors.fill: parent

        TopBar {
            title: "Создать книгу"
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

                Rectangle {
                    width: 200
                    height: 280
                    radius: 8
                    color: "#CFD8D7"
                    anchors.horizontalCenter: parent.horizontalCenter

                    Image {
                        id: coverImage
                        anchors.fill: parent
                        anchors.margins: 8
                        fillMode: Image.PreserveAspectCrop
                        visible: root.coverPath.length > 0
                        source: root.coverPath.length > 0 ? "file:///" + root.coverPath : ""
                    }

                    Text {
                        anchors.centerIn: parent
                        text: root.coverPath.length > 0 ? "" : "\nНажмите, чтобы\nзагрузить обложку"
                        color: "#9F9AA4"
                        font.pixelSize: 14
                        horizontalAlignment: Text.AlignHCenter
                        visible: root.coverPath.length === 0
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: coverDialog.open()
                    }
                }

                TextField {
                    id: titleField
                    placeholderText: "Название книги *"
                    Material.background: "#CFD8D7"
                    Layout.fillWidth: true
                    font.pixelSize: 16

                    onTextChanged: {
                        // Автоматически обновляем заголовок TopBar
                        if (text.length > 0) {
                            // Можно использовать через сигнал
                        }
                    }
                }

                TextField {
                    id: authorField
                    placeholderText: "Автор"
                    Material.background: "#CFD8D7"
                    Layout.fillWidth: true
                    text: userManager.isLoggedIn ? userManager.currentEmail : ""
                    readOnly: true
                    font.pixelSize: 14
                    opacity: 0.7
                }

                TextArea {
                    id: annotationField
                    placeholderText: "Аннотация (краткое описание книги)"
                    Material.background: "#CFD8D7"
                    Layout.fillWidth: true
                    Layout.preferredHeight: 120
                    font.pixelSize: 14
                    wrapMode: Text.Wrap
                }

                Button {
                    text: "Загрузить текст из файла (.txt / .fb2)"
                    Material.background: "#B5C9C3"
                    Material.foreground: "#FFFFFF"
                    Layout.fillWidth: true
                    font.pixelSize: 14
                    onClicked: fileDialog.open()
                }

                // Информация о загруженных главах
                Text {
                    visible: loadedChapters.length > 0
                    text: "Загружено глав: " + loadedChapters.length +
                          " | Абзацев: " + loadedChapters[0].paragraphs.length
                    font.pixelSize: 14
                    color: "#B5C9C3"
                    font.bold: true
                }

                // Предпросмотр первых абзацев
                Repeater {
                    model: loadedChapters.length > 0 ?
                           Math.min(3, loadedChapters[0].paragraphs.length) : 0

                    Rectangle {
                        width: parent.width
                        height: 60
                        radius: 6
                        color: "#F5F5F5"

                        Row {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12
                            spacing: 12

                            Text {
                                width: 30
                                text: (index + 1) + "."
                                font.pixelSize: 14
                                font.bold: true
                                color: "#9F9AA4"
                                verticalAlignment: Text.AlignTop
                            }

                            Text {
                                width: parent.width - 42
                                text: loadedChapters[0].paragraphs[index].text
                                font.pixelSize: 13
                                color: "#2C2C2C"
                                wrapMode: Text.Wrap
                                elide: Text.ElideRight
                                maximumLineCount: 2
                            }
                        }
                    }
                }

                Text {
                    visible: loadedChapters.length > 0 && loadedChapters[0].paragraphs.length > 3
                    text: "... и ещё " + (loadedChapters[0].paragraphs.length - 3) + " абзацев"
                    font.pixelSize: 12
                    color: "#9F9AA4"
                    anchors.horizontalCenter: parent.horizontalCenter
                }

                Button {
                    text: "Создать и сохранить книгу"
                    Material.background: "#B5C9C3"
                    Material.foreground: "#FFFFFF"
                    Layout.fillWidth: true
                    font.pixelSize: 16
                    font.bold: true
                    enabled: titleField.text.length > 0 &&
                             loadedChapters.length > 0 &&
                             userManager.isLoggedIn

                    onClicked: {
                        if (!userManager.isLoggedIn) {
                            console.log("Пользователь не авторизован!")
                            return
                        }

                        console.log("СОХРАНЕНИЕ КНИГИ В БД")
                        console.log("Автор ID:", userManager.currentUserId)
                        console.log("Название:", titleField.text)
                        console.log("Аннотация:", annotationField.text)
                        console.log("Обложка:", root.coverPath)
                        console.log("Глав:", loadedChapters.length)
                        console.log("Абзацев:", loadedChapters[0].paragraphs.length)

                        var success = bookParser.saveBook(
                            userManager.currentUserId,
                            titleField.text,
                            annotationField.text,
                            root.coverPath,
                            loadedChapters
                        )

                        if (success) {
                            console.log("Книга успешно сохранена в БД!")

                            // Перезагружаем список книг
                            bookListModel.loadAllBooks()
                            console.log("Список книг обновлён. Всего книг:", bookListModel.rowCount())

                            // Показываем уведомление
                            successText.text = "✅ Книга '" + titleField.text + "' успешно создана!"
                            successText.visible = true

                            // Возвращаемся на главную через 1.5 секунды
                            timer.start()
                        } else {
                            console.log("Ошибка сохранения:", bookParser.lastError())
                            errorText.text = "Ошибка: " + bookParser.lastError()
                            errorText.visible = true
                        }
                    }
                }

                // Сообщения об успехе/ошибке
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

                // Отступ снизу
                Item {
                    width: 1
                    height: 40
                }
            }
        }
    }

    FileDialog {
        id: coverDialog
        title: "Выберите обложку книги"
        nameFilters: [
            "Изображения (*.png *.jpg *.jpeg *.bmp)",
            "Все файлы (*)"
        ]
        fileMode: FileDialog.OpenFile

        onAccepted: {
            var filePath = selectedFile.toString()
            if (filePath.startsWith("file:///")) {
                filePath = filePath.substring(8)
                filePath = decodeURIComponent(filePath)
            }
            root.coverPath = filePath
            console.log("Обложка выбрана:", root.coverPath)
        }
    }

    FileDialog {
        id: fileDialog
        title: "Выберите файл книги"
        nameFilters: [
            "Текстовые файлы (*.txt)",
            "FB2 файлы (*.fb2)",
            "Все файлы (*)"
        ]
        fileMode: FileDialog.OpenFile

        onAccepted: {
            var filePath = selectedFile.toString()
            if (filePath.startsWith("file:///")) {
                filePath = filePath.substring(8)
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
                // Возвращаемся на главную
                root.stackViewRef.pop()
            }
        }
    }

    function loadFile(filePath) {
        console.log("Загрузка файла:", filePath)

        var chapters = bookParser.parseFile(filePath)

        if (chapters.length > 0) {
            loadedChapters = chapters
            console.log("Файл успешно загружен. Глав:", chapters.length)
            console.log("Абзацев в первой главе:", chapters[0].paragraphs.length)

            if (chapters[0].paragraphs.length > 0) {
                console.log("Первый абзац:", chapters[0].paragraphs[0].text)
            }

            // Скрываем сообщения об ошибках
            errorText.visible = false
        } else {
            console.log("Ошибка загрузки файла:", bookParser.lastError())
            errorText.text = "❌ " + bookParser.lastError()
            errorText.visible = true
        }
    }
}