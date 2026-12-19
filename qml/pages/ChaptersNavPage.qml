import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Layouts
import BookReader 1.0

Rectangle {
    id: root
    color: "#FFFFFF"

    property var stackViewRef: null
    property int bookId: -1
    property string bookTitle: ""

    ColumnLayout {
        anchors.fill: parent

        TopBar {
            title: "Главы: " + root.bookTitle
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
                width: Math.min(root.width - 32, 600)
                anchors.horizontalCenter: parent.horizontalCenter
                padding: 16
                spacing: 12

                Repeater {
                    model: chapterListModel

                    Rectangle {
                        width: parent.width
                        height: 60
                        radius: 8
                        color: "#CFD8D7"

                        Row {
                            anchors.fill: parent
                            anchors.leftMargin: 16
                            anchors.rightMargin: 16
                            spacing: 12

                            Text {
                                width: 40
                                text: model.orderIndex + "."
                                font.pixelSize: 16
                                font.bold: true
                                color: "#9F9AA4"
                                verticalAlignment: Text.AlignVCenter
                            }

                            Text {
                                width: parent.width - 52
                                text: model.title
                                font.pixelSize: 16
                                color: "#2C2C2C"
                                verticalAlignment: Text.AlignVCenter
                                elide: Text.ElideRight
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (root.stackViewRef) {
                                    root.stackViewRef.push(
                                        "qrc:/qt/qml/BookReader/qml/pages/ChapterReaderPage.qml",
                                        {
                                            stackViewRef: root.stackViewRef,
                                            chapterId: model.chapterId,
                                            chapterTitle: model.title,
                                            bookId: root.bookId,
                                            bookTitle: root.bookTitle
                                        }
                                    )
                                }
                            }
                        }
                    }
                }

                Text {
                    visible: chapterListModel.rowCount() === 0
                    text: "В этой книге пока нет глав"
                    font.pixelSize: 16
                    color: "#9F9AA4"
                    anchors.horizontalCenter: parent.horizontalCenter
                }

                Item { width: 1; height: 40 }
            }
        }
    }

    Component.onCompleted: {
        if (root.bookId > 0) {
            chapterListModel.loadByBookId(root.bookId)
        } else {
            chapterListModel.clear()
        }
    }
}