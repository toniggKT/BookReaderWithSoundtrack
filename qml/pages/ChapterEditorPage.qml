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
    property int currentChapterIndex: -1

    // Трек, который сейчас считается активным
    property string activeTrackPath: ""

    ColumnLayout {
        anchors.fill: parent

        TopBar {
            title: root.chapterTitle.length > 0 ? root.chapterTitle : root.bookTitle
            stackViewRef: root.stackViewRef
            Layout.fillWidth: true
        }

        ListView {
            id: listView
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.leftMargin: 24
            Layout.rightMargin: 24
            Layout.topMargin: 16
            Layout.bottomMargin: 16
            model: paragraphModel
            spacing: 12
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            delegate: Item {
                id: paraItem
                width: listView.width
                height: Math.max(paraFrame.height, 40)

                Row {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    spacing: 8

                    Item {
                        width: 36
                        height: 36
                        anchors.verticalCenter: paraFrame.verticalCenter

                        Button {
                            anchors.centerIn: parent
                            width: 32
                            height: 32
                            padding: 0
                            text: (audioManager.isPlaying && audioManager.currentTrack === model.trackPath) ? "❚❚" : "▶"
                            visible: model.hasTrack
                            Material.background: "#B5C9C3"
                            Material.foreground: "#FFFFFF"

                            onClicked: {
                                if (audioManager.isPlaying && audioManager.currentTrack === model.trackPath) {
                                    audioManager.pause()
                                } else {
                                    audioManager.play(model.trackPath)
                                    root.activeTrackPath = model.trackPath
                                }
                            }
                        }
                    }

                    Rectangle {
                        id: paraFrame
                        width: parent.width - 44
                        height: paraRow.height + 16
                        radius: 8
                        color: model.hasTrack ? "#F8FBFA" : "transparent"
                        border.color: model.hasTrack ? "#DCE6E3" : "transparent"
                        border.width: model.hasTrack ? 1 : 0

                        Behavior on color { ColorAnimation { duration: 150 } }

                        Row {
                            id: paraRow
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.margins: 8
                            spacing: 12

                            Text {
                                width: 30
                                text: model.orderIndex + "."
                                font.pixelSize: 14
                                color: "#9F9AA4"
                                font.bold: true
                            }

                            Text {
                                width: parent.width - 42
                                text: model.text
                                font.pixelSize: 16
                                color: "#2C2C2C"
                                wrapMode: Text.Wrap
                                lineHeight: 1.5
                            }
                        }
                    }
                }
            }

            // Пересчёт при завершении прокрутки
            onMovementEnded: updateActiveTrack()

            // Пересчёт во время прокрутки (с задержкой, чтобы не дёргать плеер)
            onContentYChanged: scrollTimer.restart()

            // После загрузки/смены абзацев
            onCountChanged: Qt.callLater(updateActiveTrack)
        }

        // Навигация между главами
        Row {
            Layout.fillWidth: true
            Layout.leftMargin: 24
            Layout.rightMargin: 24
            Layout.bottomMargin: 8
            spacing: 12
            visible: root.bookId > 0

            Button {
                text: "← Предыдущая"
                width: (parent.width - 12) / 2
                Material.background: "#B5C9C3"
                Material.foreground: "#2C2C2C"
                enabled: root.currentChapterIndex > 0
                onClicked: {
                    if (root.currentChapterIndex > 0) {
                        root.activeTrackPath = ""
                        audioManager.stop()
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
                        root.activeTrackPath = ""
                        audioManager.stop()
                        loadChapter(root.currentChapterIndex + 1)
                    }
                }
            }
        }
    }

    // Дебаунс-таймер для плавности при прокрутке
    Timer {
        id: scrollTimer
        interval: 200
        onTriggered: updateActiveTrack()
    }

    function updateActiveTrack() {
        var newTrack = ""
        var viewTop = listView.contentY
        var viewBottom = listView.contentY + listView.height

        for (var i = 0; i < paragraphModel.rowCount(); i++) {
            var item = listView.itemAtIndex(i)
            if (!item)
                continue

            var track = paragraphModel.getTrackPath(i)
            if (track.length === 0)
                continue

            // Абзац виден, если пересекается с областью просмотра
            if (item.y + item.height > viewTop && item.y < viewBottom) {
                newTrack = track
                break
            }
        }

        if (newTrack === root.activeTrackPath)
            return

        root.activeTrackPath = newTrack

        if (newTrack.length === 0) {
            audioManager.stop()
        } else {
            audioManager.fadeToTrack(newTrack)
        }
    }

    Component.onCompleted: {
        if (root.bookId > 0) {
            chapterListModel.loadByBookId(root.bookId)
        } else if (root.chapterId > 0) {
            paragraphModel.loadByChapterId(root.chapterId)
        } else {
            paragraphModel.clear()
        }
    }

    onChapterIdChanged: {
        root.activeTrackPath = ""
        audioManager.stop()
    }

    Connections {
        target: paragraphModel
        function onModelReset() {
            Qt.callLater(updateActiveTrack)
        }
    }

    Connections {
        target: chapterListModel
        function onModelReset() {
            if (chapterListModel.rowCount() > 0) {
                if (root.chapterId > 0) {
                    findCurrentIndex()
                } else {
                    loadChapter(0)
                }
            }
        }
    }

    function findCurrentIndex() {
        for (var i = 0; i < chapterListModel.rowCount(); i++) {
            if (chapterListModel.getChapterId(i) === root.chapterId) {
                root.currentChapterIndex = i
                return
            }
        }
        root.currentChapterIndex = 0
    }

    function loadChapter(index) {
        if (index < 0 || index >= chapterListModel.rowCount())
            return

        root.chapterId = chapterListModel.getChapterId(index)
        root.chapterTitle = chapterListModel.getChapterTitle(index)
        root.currentChapterIndex = index

        listView.positionViewAtBeginning()
        paragraphModel.loadByChapterId(root.chapterId)
    }
}