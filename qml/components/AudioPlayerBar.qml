import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Layouts

Rectangle {
    id: root
    height: audioManager.isPlaying ? 60 : 0
    color: "#CAB1BD"
    Behavior on height { NumberAnimation { duration: 200 } }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 16
        anchors.rightMargin: 16
        spacing: 12

        Text {
            text: {
                var track = audioManager.currentTrack
                if (track.length > 0) {
                    var parts = track.split("/")
                    return "♪ " + parts[parts.length - 1]
                }
                return ""
            }
            font.pixelSize: 14
            color: "#2C2C2C"
            Layout.fillWidth: true
            elide: Text.ElideMiddle
        }

        Slider {
            id: volumeSlider
            from: 0
            to: 100
            value: audioManager.volume
            Layout.preferredWidth: 100
            onValueChanged: audioManager.setVolume(value)
        }

        Button {
            text: audioManager.isPlaying ? "❚❚" : "▶"
            Material.background: "#B5C9C3"
            Material.foreground: "#FFFFFF"
            onClicked: {
                if (audioManager.isPlaying) {
                    audioManager.pause()
                } else if (audioManager.currentTrack.length > 0) {
                    audioManager.play(audioManager.currentTrack)
                }
            }
        }

        Button {
            text: "■"
            Material.background: "#B5C9C3"
            Material.foreground: "#FFFFFF"
            onClicked: audioManager.fadeOut()
        }
    }
}