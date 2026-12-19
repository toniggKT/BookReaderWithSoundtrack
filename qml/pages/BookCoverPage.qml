import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Layouts
import BookReader 1.0

Rectangle {
    id: root
    color: "#FFFFFF"

    property var stackViewRef: null
    property string bookTitle: "Неизвестная книга"
    property int bookId: -1
    property string annotation: ""
    property string coverPath: ""
    property int authorId: -1
    property string authorEmail: ""

    ColumnLayout {
        anchors.fill: parent

        TopBar {
            title: root.bookTitle
            stackViewRef: root.stackViewRef
            Layout.fillWidth: true
            z: 10
        }

        Flickable {
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentHeight: contentColumn.height
            clip: true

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
                        text: "Обложка"
                        color: "#9F9AA4"
                        font.pixelSize: 16
                        visible: root.coverPath.length === 0
                    }
                }

                // Название книги
                Text {
                    text: root.bookTitle
                    font.pixelSize: 24
                    font.bold: true
                    color: "#2C2C2C"
                    anchors.horizontalCenter: parent.horizontalCenter
                    wrapMode: Text.Wrap
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                }

                // Имя автора
                Text {
                    text: root.authorEmail.length > 0 ? root.authorEmail : "Автор"
                    font.pixelSize: 16
                    color: "#9F9AA4"
                    anchors.horizontalCenter: parent.horizontalCenter
                }

                // Аннотация
                Text {
                    width: parent.width
                    text: root.annotation.length > 0
                          ? root.annotation
                          : "Аннотация книги. Здесь будет описание сюжета, жанр и другая информация о произведении."
                    font.pixelSize: 14
                    color: "#2C2C2C"
                    wrapMode: Text.Wrap
                }

                Button {
                    width: parent.width
                    text: "Читать"
                    Material.background: "#B5C9C3"
                    Material.foreground: "#FFFFFF"
                    onClicked: {
                        if (root.stackViewRef && root.bookId > 0) {
                            root.stackViewRef.push(
                                "qrc:/qt/qml/BookReader/qml/pages/ChapterReaderPage.qml",
                                {
                                    stackViewRef: root.stackViewRef,
                                    bookId: root.bookId,
                                    bookTitle: root.bookTitle
                                }
                            )
                        } else {
                            console.log("Книга не имеет ID — это заглушка")
                        }
                    }
                }

                Button {
                    width: parent.width
                    text: "Навигация по главам"
                    Material.background: "#E7CFCD"
                    Material.foreground: "#2C2C2C"
                    enabled: root.bookId > 0
                    onClicked: {
                        if (root.bookId <= 0) {
                            console.log("Это заглушка, книга не существует")
                            return
                        }
                        if (root.stackViewRef) {
                            root.stackViewRef.push(
                                "qrc:/qt/qml/BookReader/qml/pages/ChaptersNavPage.qml",
                                {
                                    stackViewRef: root.stackViewRef,
                                    bookId: root.bookId,
                                    bookTitle: root.bookTitle
                                }
                            )
                        }
                    }
                }


                Button {
                    width: parent.width
                    text: "В избранное"
                    Material.background: "#CAB1BD"
                    Material.foreground: "#FFFFFF"
                    onClicked: {
                        console.log("Добавление в избранное:", root.bookId)
                    }
                }

                Button {
                    visible: userManager.isLoggedIn && userManager.currentUserId === root.authorId
                    width: parent.width
                    text: "Редактировать книгу"
                    Material.background: "#9F9AA4"
                    Material.foreground: "#FFFFFF"
                    onClicked: {
                        if (root.stackViewRef) {
                            root.stackViewRef.push(
                                "qrc:/qt/qml/BookReader/qml/pages/BookEditPage.qml",
                                {
                                    stackViewRef: root.stackViewRef,
                                    bookId: root.bookId,
                                    bookTitle: root.bookTitle,
                                    annotation: root.annotation,
                                    coverPath: root.coverPath
                                }
                            )
                        }
                    }
                }

                Item { width: 1; height: 40 }
            }
        }
    }
}