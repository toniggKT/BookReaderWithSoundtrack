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
    property int bookId: -1
    property string bookTitle: ""
    property string annotation: ""
    property string coverPath: ""

    ColumnLayout {
        anchors.fill: parent

        TopBar {
            title: "Редактировать книгу"
            stackViewRef: root.stackViewRef
            Layout.fillWidth: true
        }

        Flickable {
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentHeight: contentColumn.height
            clip: true

            // Ограничиваем ширину контента и центрируем
            Column {
                id: contentColumn
                width: Math.min(root.width - 48, 500)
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
                        anchors.fill: parent
                        anchors.margins: 8
                        fillMode: Image.PreserveAspectCrop
                        visible: root.coverPath.length > 0
                        source: root.coverPath.length > 0 ? "file:///" + root.coverPath : ""
                    }

                    Text {
                        anchors.centerIn: parent
                        text: "Нажмите, чтобы изменить обложку"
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
                    placeholderText: "Название ..."
                    Material.background: "#CFD8D7"
                    width: parent.width
                    text: root.bookTitle
                    font.pixelSize: 16
                }

                TextArea {
                    id: annotationField
                    placeholderText: "Аннотация"
                    Material.background: "#CFD8D7"
                    width: parent.width
                    text: root.annotation
                    font.pixelSize: 14
                    wrapMode: Text.Wrap
                }

                Button {
                    text: "Сохранить изменения"
                    Material.background: "#B5C9C3"
                    Material.foreground: "#FFFFFF"
                    width: parent.width
                    onClicked: {
                        console.log("Сохранение изменений книги ID:", root.bookId)
                        console.log("Название:", titleField.text)
                        console.log("Аннотация:", annotationField.text)
                        console.log("Обложка:", root.coverPath)

                        var success = bookParser.updateBook(
                            root.bookId,
                            titleField.text,
                            annotationField.text,
                            root.coverPath
                        )

                        if (success) {
                            successText.text = "Изменения сохранены!"
                            successText.visible = true
                            bookListModel.loadAllBooks()
                            timer.start()
                        } else {
                            errorText.text = "Ошибка: " + bookParser.lastError()
                            errorText.visible = true
                        }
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

                Button {
                    text: "Добавить главу"
                    Material.background: "#E7CFCD"
                    Material.foreground: "#2C2C2C"
                    width: parent.width
                    onClicked: {
                        if (root.stackViewRef) {
                            root.stackViewRef.push(
                                "qrc:/qt/qml/BookReader/qml/pages/ChapterEditorPage.qml",
                                {
                                    stackViewRef: root.stackViewRef,
                                    bookId: root.bookId
                                }
                            )
                        }
                    }
                }

                Item { width: 1; height: 40 }
            }
        }
    }

    FileDialog {
        id: coverDialog
        title: "Выберите обложку книги"
        nameFilters: ["Изображения (*.png *.jpg *.jpeg *.bmp)", "Все файлы (*)"]
        fileMode: FileDialog.OpenFile

        onAccepted: {
            var filePath = selectedFile.toString()
            if (filePath.startsWith("file:///")) {
                filePath = filePath.substring(8)
                filePath = decodeURIComponent(filePath)
            }
            root.coverPath = filePath
        }
    }

    Timer {
        id: timer
        interval: 1500
        onTriggered: {
            if (root.stackViewRef) root.stackViewRef.pop()
        }
    }
}