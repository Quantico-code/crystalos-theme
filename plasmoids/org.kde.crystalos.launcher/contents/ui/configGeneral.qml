import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    property alias cfg_reduceMotion: reduceMotion.checked

    QQC2.CheckBox {
        id: reduceMotion
        text: "Reduce motion"
    }

    QQC2.Label {
        text: "On: the launcher only fades. Off: tiles lift and scale a little."
        wrapMode: Text.WordWrap
        font: Kirigami.Theme.smallFont
    }
}
