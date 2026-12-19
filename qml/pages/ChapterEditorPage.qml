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

    property var soundtracks: []
    property int tracksRevision: 0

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
            clip: true

            Column {
                id: contentColumn
                width: Math.min(parent.width, 600)
                anchors.horizontalCenter: parent.horizontalCenter
                padding: 16
                spacing: 16

                RowLayout {
                    width: parent.width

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
                        onValueChanged: root.chapterNumber = value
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
                    width: parent.width
                    onClicked: fileDialog.open()
                }

                Text {
                    visible: loadedChapters.length > 0 && loadedChapters[0] !== undefined
                    text: "Загружено абзацев: " + loadedChapters[0].paragraphs.length
                    font.pixelSize: 14
                    color: "#9F9AA4"
                }

                Rectangle {
                    width: parent.width
                    height: soundtracksColumn.height + 24
                    radius: 8
                    color: "#F5F5F5"
                    visible: loadedChapters.length > 0 && loadedChapters[0] !== undefined

                    Column {
                        id: soundtracksColumn
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 12
                        spacing: 12

                        Row {
                            width: parent.width
                            spacing: 12

                            Text {
                                text: "Саундтреки для главы"
                                font.pixelSize: 16
                                font.bold: true
                                color: "#2C2C2C"
                                width: parent.width - addTrackBtn.width - 12
                            }

                            Button {
                                id: addTrackBtn
                                text: "+ Добавить"
                                Material.background: "#CAB1BD"
                                Material.foreground: "#FFFFFF"
                                onClicked: audioDialog.open()
                            }
                        }

                        Text {
                            text: "Добавьте аудиофайлы и укажите диапазоны абзацев."
                            font.pixelSize: 12
                            color: "#9F9AA4"
                            wrapMode: Text.Wrap
                            width: parent.width
                        }

                        ListView {
                            width: parent.width
                            height: contentHeight
                            model: root.soundtracks
                            interactive: false
                            spacing: 8

                            delegate: Rectangle {
                                width: ListView.view.width
                                height: soundtrackRow.height + 16
                                radius: 6
                                color: "#FFFFFF"
                                border.color: "#CFD8D7"
                                border.width: 1

                                Row {
                                    id: soundtrackRow
                                    anchors.left: parent.left
                                    anchors.right: parent.right
                                    anchors.top: parent.top
                                    anchors.margins: 8
                                    spacing: 8

                                    // Имя файла и кнопки
                                    Column {
                                        width: 140
                                        spacing: 6

                                        Text {
                                            text: {
                                                var st = model.modelData
                                                if (st && st.path) {
                                                    var parts = st.path.split("/")
                                                    return "♪ " + parts[parts.length - 1]
                                                }
                                                return ""
                                            }
                                            font.pixelSize: 12
                                            color: "#2C2C2C"
                                            elide: Text.ElideMiddle
                                            width: parent.width
                                        }

                                        Row {
                                            spacing: 6

                                            // Кнопка Play
                                            Rectangle {
                                                    width: 32
                                                    height: 28
                                                    radius: 6
                                                    color: playArea.pressed ? "#9FB8B1" : "#B5C9C3"

                                                    Text {
                                                        anchors.centerIn: parent
                                                        text: "▶"
                                                        color: "#FFFFFF"
                                                        font.pixelSize: 13
                                                        font.bold: true
                                                    }

                                                    MouseArea {
                                                        id: playArea
                                                        anchors.fill: parent
                                                        onClicked: {
                                                            var st = model.modelData
                                                            if (st && st.path) {
                                                                audioManager.play(st.path)
                                                            }
                                                        }
                                                    }
                                                }

                                            // Кнопка Stop
                                            Rectangle {
                                                   width: 32
                                                   height: 28
                                                   radius: 6
                                                   color: stopArea.pressed ? "#D8B9B6" : "#E7CFCD"

                                                   Text {
                                                       anchors.centerIn: parent
                                                       text: "■"
                                                       color: "#2C2C2C"
                                                       font.pixelSize: 12
                                                       font.bold: true
                                                   }

                                                   MouseArea {
                                                       id: stopArea
                                                       anchors.fill: parent
                                                       onClicked: audioManager.stop()
                                                   }
                                               }
                                           }
                                    }
                                    // Диапазон абзацев
                                    Row {
                                        spacing: 4

                                        Text {
                                            text: "С:"
                                            font.pixelSize: 12
                                            color: "#2C2C2C"
                                            anchors.verticalCenter: parent.verticalCenter
                                        }

                                        TextField {
                                            id: fromField
                                            width: 50
                                            height: 32
                                            text: model.modelData ? model.modelData.from : 1
                                            font.pixelSize: 13
                                            horizontalAlignment: Text.AlignHCenter
                                            validator: IntValidator {
                                                bottom: 1
                                                top: loadedChapters.length > 0 && loadedChapters[0] !== undefined
                                                     ? loadedChapters[0].paragraphs.length : 1
                                            }

                                            onTextEdited: {
                                                if (text.length > 0) {
                                                    root.updateTrackRange(index, true, text)
                                                }
                                            }

                                            onEditingFinished: {
                                                var st = root.soundtracks[index]
                                                if (st) {
                                                    if (st.from > st.to)
                                                        st.to = st.from
                                                    root.soundtracks[index] = st
                                                    text = st.from
                                                    toField.text = st.to
                                                    root.tracksRevision++
                                                }
                                            }
                                        }

                                        Text {
                                            text: "По:"
                                            font.pixelSize: 12
                                            color: "#2C2C2C"
                                            anchors.verticalCenter: parent.verticalCenter
                                        }

                                        TextField {
                                            id: toField
                                            width: 50
                                            height: 32
                                            text: model.modelData ? model.modelData.to : 1
                                            font.pixelSize: 13
                                            horizontalAlignment: Text.AlignHCenter
                                            validator: IntValidator {
                                                bottom: 1
                                                top: loadedChapters.length > 0 && loadedChapters[0] !== undefined
                                                     ? loadedChapters[0].paragraphs.length : 1
                                            }

                                            onTextEdited: {
                                                if (text.length > 0) {
                                                    root.updateTrackRange(index, false, text)
                                                }
                                            }

                                            onEditingFinished: {
                                                var st = root.soundtracks[index]
                                                if (st) {
                                                    if (st.to < st.from)
                                                        st.from = st.to
                                                    root.soundtracks[index] = st
                                                    text = st.to
                                                    fromField.text = st.from
                                                    root.tracksRevision++
                                                }
                                            }
                                        }
                                    }

                                    // Кнопка удаления
                                    Button {
                                        width: 32
                                        height: 28
                                        padding: 0
                                        topPadding: 0
                                        bottomPadding: 0
                                        leftPadding: 0
                                        rightPadding: 0
                                        text: "✕"
                                        anchors.verticalCenter: parent.verticalCenter
                                        background: Rectangle {
                                            radius: 6
                                            color: parent.down ? "#D8B9B6" : "#E7CFCD"
                                        }
                                        contentItem: Text {
                                            text: parent.text
                                            color: "#2C2C2C"
                                            font.pixelSize: 14
                                            font.bold: true
                                            horizontalAlignment: Text.AlignHCenter
                                            verticalAlignment: Text.AlignVCenter
                                        }
                                        onClicked: {
                                            var arr = []
                                            for (var i = 0; i < root.soundtracks.length; i++) {
                                                if (i !== index) {
                                                    arr.push(root.soundtracks[i])
                                                }
                                            }
                                            root.soundtracks = arr
                                            root.tracksRevision++
                                        }
                                    }
                                }
                            }
                        }

                        Text {
                            visible: root.soundtracks.length === 0
                            text: "Саундтреки не добавлены"
                            font.pixelSize: 12
                            color: "#9F9AA4"
                            anchors.horizontalCenter: parent.horizontalCenter
                        }
                    }
                }

                Repeater {
                    model: loadedChapters.length > 0 && loadedChapters[0] !== undefined
                           ? loadedChapters[0].paragraphs.length : 0

                    Rectangle {
                        width: parent.width
                        height: 50
                        radius: 6
                        color: isParagraphInAnyTrack(index + 1) ? "#F5EAE9" : "#F5F5F5"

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
                            }

                            Text {
                                width: parent.width - 42
                                text: {
                                    if (loadedChapters.length > 0 && loadedChapters[0] !== undefined) {
                                        return loadedChapters[0].paragraphs[index].text
                                    }
                                    return ""
                                }
                                font.pixelSize: 13
                                color: "#2C2C2C"
                                wrapMode: Text.Wrap
                                elide: Text.ElideRight
                                maximumLineCount: 2
                            }
                        }
                    }
                }

                Button {
                    text: "Сохранить главу"
                    Material.background: "#B5C9C3"
                    Material.foreground: "#FFFFFF"
                    width: parent.width
                    font.pixelSize: 16
                    enabled: loadedChapters.length > 0 && root.bookId > 0

                    onClicked: {
                        console.log("Сохранение главы " + root.chapterNumber + "...")
                        console.log("Саундтреков:", root.soundtracks.length)

                        var paragraphsData = loadedChapters[0].paragraphs
                        var maxP = paragraphsData.length

                        var success = bookParser.saveOrUpdateChapter(
                            root.bookId,
                            chapterTitleField.text,
                            root.chapterNumber,
                            paragraphsData
                        )

                        if (!success) {
                            errorText.text = "Ошибка сохранения главы: " + bookParser.lastError()
                            errorText.visible = true
                            return
                        }

                        var chapterId = bookParser.getChapterId(root.bookId, root.chapterNumber)
                        if (chapterId <= 0) {
                            console.log("Не удалось получить ID главы")
                            return
                        }

                        bookParser.removeAudioTracksForChapter(chapterId)

                        for (var i = 0; i < root.soundtracks.length; i++) {
                            var st = root.soundtracks[i]
                            var fromVal = Math.max(1, Math.min(maxP, st.from))
                            var toVal = Math.max(1, Math.min(maxP, st.to))
                            if (fromVal > toVal) {
                                var tmp = fromVal
                                fromVal = toVal
                                toVal = tmp
                            }

                            var parts = st.path.split("/")
                            var fileName = parts[parts.length - 1]

                            console.log("Привязка трека", fileName, "к абзацам", fromVal, "-", toVal)

                            var trackSuccess = bookParser.attachTrackToParagraphRange(
                                chapterId,
                                userManager.currentUserId,
                                fromVal,
                                toVal,
                                st.path,
                                fileName
                            )

                            if (trackSuccess) {
                                console.log("Трек", fileName, "привязан к абзацам", fromVal, "-", toVal)
                            } else {
                                console.log("Ошибка привязки трека:", bookParser.lastError())
                            }
                        }

                        audioManager.stop()

                        successText.text = "Глава " + root.chapterNumber + " сохранена!"
                        successText.visible = true
                        timer.start()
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
                    width: parent.width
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

                Item { width: 1; height: 40 }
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
            var filePath = selectedFile
            if (filePath.toString().startsWith("file:///")) {
                filePath = filePath.toString().substring(8)
                filePath = decodeURIComponent(filePath)
            }

            if (trackValidator.isValidAudioFile(filePath)) {
                var maxP = loadedChapters.length > 0 && loadedChapters[0] !== undefined
                           ? loadedChapters[0].paragraphs.length : 1

                var defaultFrom = 1
                var defaultTo = maxP

                if (root.soundtracks.length > 0) {
                    var maxTo = 0
                    for (var k = 0; k < root.soundtracks.length; k++) {
                        if (root.soundtracks[k].to > maxTo)
                            maxTo = root.soundtracks[k].to
                    }
                    if (maxTo < maxP) {
                        defaultFrom = maxTo + 1
                        defaultTo = maxP
                    } else {
                        defaultFrom = 1
                        defaultTo = maxP
                    }
                }

                var newTrack = {
                    path: filePath,
                    from: defaultFrom,
                    to: defaultTo
                }
                var arr = root.soundtracks.slice()
                arr.push(newTrack)
                root.soundtracks = arr
                root.tracksRevision++

                console.log("Добавлен саундтрек:", filePath, "диапазон:", defaultFrom, "-", defaultTo)
                errorText.visible = false
            } else {
                errorText.text = "Неподдерживаемый формат аудио или файл слишком большой"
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

    function updateTrackRange(idx, isFrom, rawVal) {
        if (idx < 0 || idx >= root.soundtracks.length)
            return

        var maxP = loadedChapters.length > 0 && loadedChapters[0] !== undefined
                   ? loadedChapters[0].paragraphs.length : 1
        var val = parseInt(rawVal)
        if (isNaN(val))
            return

        if (val < 1) val = 1
        if (val > maxP) val = maxP

        var st = root.soundtracks[idx]
        if (isFrom)
            st.from = val
        else
            st.to = val

        root.soundtracks[idx] = st
        root.tracksRevision++
    }

    function loadFile(filePath) {
        console.log("Загрузка файла:", filePath)

        var chapters = bookParser.parseFile(filePath)

        if (chapters.length > 0) {
            loadedChapters = chapters
            console.log("Файл успешно загружен. Абзацев:", chapters[0].paragraphs.length)
            root.soundtracks = []
            root.tracksRevision++
        } else {
            console.log("Ошибка загрузки файла:", bookParser.lastError())
            errorText.text = "Ошибка: " + bookParser.lastError()
            errorText.visible = true
        }
    }

    function isParagraphInAnyTrack(orderIndex) {
        var rev = root.tracksRevision
        for (var i = 0; i < root.soundtracks.length; i++) {
            var st = root.soundtracks[i]
            if (st && orderIndex >= st.from && orderIndex <= st.to) {
                return true
            }
        }
        return false
    }
}