import QtQuick

Item {
    id: root
    property real value: 0
    property string label: "CPU"
    property color accent: "#38bdf8"
    property bool compact: false
    signal clicked()

    implicitWidth: compact ? 38 : 104
    implicitHeight: compact ? 34 : 112

    Canvas {
        id: canvas
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.compact ? 32 : 76
        height: width

        onPaint: {
            const context = getContext("2d");
            const center = width / 2;
            const lineWidth = root.compact ? 3 : 7;
            const radius = center - lineWidth;
            context.clearRect(0, 0, width, height);
            context.lineWidth = lineWidth;
            context.lineCap = "round";
            context.strokeStyle = "#203247";
            context.beginPath();
            context.arc(center, center, radius, -Math.PI / 2, Math.PI * 1.5);
            context.stroke();
            context.strokeStyle = root.accent;
            context.beginPath();
            context.arc(center, center, radius, -Math.PI / 2,
                        -Math.PI / 2 + Math.PI * 2 * Math.max(0, Math.min(100, root.value)) / 100);
            context.stroke();
        }

        Text {
            anchors.centerIn: parent
            text: Math.round(root.value) + (root.compact ? "" : "%")
            color: "#e6f0f7"
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: root.compact ? 8 : 15
            font.weight: Font.Bold
        }
    }

    Text {
        visible: !root.compact
        anchors.top: canvas.bottom
        anchors.topMargin: 8
        anchors.horizontalCenter: parent.horizontalCenter
        text: root.label
        color: root.accent
        font.family: "Noto Sans"
        font.pixelSize: 11
        font.weight: Font.DemiBold
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }

    onValueChanged: canvas.requestPaint()
    onAccentChanged: canvas.requestPaint()
    Component.onCompleted: canvas.requestPaint()
}
