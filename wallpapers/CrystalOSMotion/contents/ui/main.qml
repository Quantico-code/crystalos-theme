// CrystalOS Aurora Motion: a slow drift and breath of the aurora.
// One image, moved a few pixels over 40 seconds. No shader, no particles.

import QtQuick

Item {
    id: root

    Image {
        id: frame
        anchors.fill: parent
        source: "images/aurora.jpg"
        fillMode: Image.PreserveAspectCrop
        scale: 1.06
        smooth: true
        asynchronous: true
    }

    // Drift left and back, 20 seconds each way.
    SequentialAnimation on x {
        running: true
        loops: Animation.Infinite
        NumberAnimation { to: -22; duration: 20000; easing.type: Easing.InOutSine }
        NumberAnimation { to: 0; duration: 20000; easing.type: Easing.InOutSine }
    }

    // Breathe in and out at the same slow pace.
    SequentialAnimation on scale {
        running: true
        loops: Animation.Infinite
        NumberAnimation { to: 1.09; duration: 20000; easing.type: Easing.InOutSine }
        NumberAnimation { to: 1.06; duration: 20000; easing.type: Easing.InOutSine }
    }
}
