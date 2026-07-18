import QtQuick

Rectangle {
    id: root
    property string icon: ""
    property string label: ""
    property color accent: "#38bdf8"
    property bool active: false
    property bool compact: false
    signal clicked()

    implicitWidth: compact ? 36 : Math.max(42, content.implicitWidth + 22)
    implicitHeight: 32
    radius: 9
    color: active ? Qt.rgba(accent.r, accent.g, accent.b, 0.16) : (mouse.containsMouse ? "#111a26" : "transparent")
    border.width: active || mouse.containsMouse ? 1 : 0
    border.color: active ? accent : "#203247"

    Behavior on color { ColorAnimation { duration: 140 } }

    Row {
        id: content
        anchors.centerIn: parent
        spacing: root.label.length > 0 ? 7 : 0

        Text {
            text: root.icon
            color: root.active || mouse.containsMouse ? root.accent : "#8fa2b5"
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 15
            anchors.verticalCenter: parent.verticalCenter
        }

        Text {
            visible: root.label.length > 0 && !root.compact
            text: root.label
            color: root.active ? root.accent : "#e6f0f7"
            font.family: "Noto Sans"
            font.pixelSize: 12
            font.weight: Font.DemiBold
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}

