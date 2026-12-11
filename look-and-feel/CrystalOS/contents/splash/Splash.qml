// CrystalOS splash screen for KDE Plasma 6.
// Shows the aurora, the gem and the CrystalOS name while the desktop loads.

import QtQuick

Item {
    id: root

    Image {
        id: backdrop
        anchors.fill: parent
        source: "images/background.jpg"
        fillMode: Image.PreserveAspectCrop
    }

    // Darken the middle a little so the white letters stay easy to read.
    Rectangle {
        anchors.fill: parent
        color: "#4006161C"
    }

    Image {
        id: gem
        width: 132
        height: 132
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: -56
        source: "images/gem.svg"
        fillMode: Image.PreserveAspectFit
        smooth: true

        SequentialAnimation on opacity {
            running: true
            loops: Animation.Infinite
            NumberAnimation { to: 0.72; duration: 1400; easing.type: Easing.InOutQuad }
            NumberAnimation { to: 1.0; duration: 1400; easing.type: Easing.InOutQuad }
        }
    }

    Text {
        id: title
        anchors.top: gem.bottom
        anchors.topMargin: 26
        anchors.horizontalCenter: parent.horizontalCenter
        text: "CrystalOS"
        color: "#EAF6F2"
        font.pixelSize: 46
        font.weight: Font.Light
        font.letterSpacing: 8
    }

    Text {
        anchors.top: title.bottom
        anchors.topMargin: 12
        anchors.horizontalCenter: parent.horizontalCenter
        text: "Focus. Research. Create."
        color: "#A8F0DC"
        font.pixelSize: 16
        font.letterSpacing: 3
    }

    Text {
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 54
        anchors.horizontalCenter: parent.horizontalCenter
        text: "The OS for Learning."
        color: "#93B3B0"
        font.pixelSize: 13
        font.letterSpacing: 2
    }
}
