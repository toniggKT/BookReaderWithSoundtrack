import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Layouts
import BookReader 1.0

Rectangle {
    id: root
    color: "#FFFFFF"

    property var stackViewRef: null
    property int chapterId: -1
    property string chapterTitle: ""
    property int bookId: -1
    property string bookTitle: ""

    // Индекс текущей главы в списке
    property int currentChapterIndex: -1

    ColumnLayout {
        anchors.fill: parent

        TopBar {
            title: root.chapterTitle.length > 0 ? root.chapterTitle : root.bookTitle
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
                width: Math.min(root.width - 48, 600)
                anchors.horizontalCenter: parent.horizontalCenter
                padding: 24
                spacing: 16

                // Название главы
                Text {
                    visible: root.chapterTitle.length > 0
                    text: root.chapterTitle
                    font.pixelSize: 22
                    font.bold: true
                    color: "#2C2C2C"
                    width: parent.width
                    wrapMode: Text.Wrap
                }

                // Абзацы
                Repeater {
                    model: paragraphModel

                    Row {
                        width: parent.width
                        spacing: 12

                        Text {
                            width: 40
                            text: model.orderIndex + "."
                            font.pixelSize: 14
                            color: "#9F9AA4"
                            font.bold: true
                        }

                        Text {
                            width: parent.width - 52
                            text: model.text
                            font.pixelSize: 16
                            color: "#2C2C2C"
                            wrapMode: Text.Wrap
                            lineHeight: 1.5
                        }
                    }
                }

                Text {
                    visible: paragraphModel.rowCount() === 0
                    text: "В этой главе пока нет текста"
                    font.pixelSize: 16
                    color: "#9F9AA4"
                    anchors.horizontalCenter: parent.horizontalCenter
                }

                // Навигация между главами
                Row {
                    width: parent.width
                    spacing: 12
                    visible: root.bookId > 0

                    Button {
                        text: "← Предыдущая"
                        width: (parent.width - 12) / 2
                        Material.background: "#E7CFCD"
                        Material.foreground: "#2C2C2C"
                        enabled: root.currentChapterIndex > 0
                        onClicked: {
                            if (root.currentChapterIndex > 0) {
                                loadChapter(root.currentChapterIndex - 1)
                            }
                        }
                    }

                    Button {
                        text: "Следующая →"
                        width: (parent.width - 12) / 2
                        Material.background: "#B5C9C3"
                        Material.foreground: "#FFFFFF"
                        enabled: root.currentChapterIndex < chapterListModel.rowCount() - 1
                        onClicked: {
                            if (root.currentChapterIndex < chapterListModel.rowCount() - 1) {
                                loadChapter(root.currentChapterIndex + 1)
                            }
                        }
                    }
                }

                Item { width: 1; height: 40 }
            }
        }
    }

    // При открытии страницы
    Component.onCompleted: {
        console.log("ChapterReaderPage открыт. bookId:", root.bookId, "chapterId:", root.chapterId)

        if (root.bookId > 0) {
            // Загружаем список глав книги
            chapterListModel.loadByBookId(root.bookId)
        }
    }

    // Когда список глав загружен
    Connections {
        target: chapterListModel

        function onModelReset() {
            console.log("Список глав загружен. Количество:", chapterListModel.rowCount())

            if (chapterListModel.rowCount() > 0) {
                if (root.chapterId > 0) {
                    // Открыли конкретную главу из навигации - ищем её в списке
                    findCurrentIndex()
                } else {
                    // Открыли через "Читать" - загружаем первую главу
                    console.log("Загружаем первую главу")
                    loadChapter(0)
                }
            }
        }
    }

    // Находим индекс текущей главы в списке
    function findCurrentIndex() {
        for (var i = 0; i < chapterListModel.rowCount(); i++) {
            var id = chapterListModel.getChapterId(i)
            if (id === root.chapterId) {
                root.currentChapterIndex = i
                console.log("Найдена текущая глава, индекс:", i)
                return
            }
        }
        root.currentChapterIndex = 0
    }

    // Загружаем главу по индексу
    function loadChapter(index) {
        if (index < 0 || index >= chapterListModel.rowCount()) {
            console.log("Индекс вне диапазона:", index)
            return
        }

        var id = chapterListModel.getChapterId(index)
        var title = chapterListModel.getChapterTitle(index)

        console.log("Загрузка главы:", index, "ID:", id, "Название:", title)

        root.chapterId = id
        root.chapterTitle = title
        root.currentChapterIndex = index

        // Загружаем абзацы для этой главы
        paragraphModel.loadByChapterId(id)
    }
}