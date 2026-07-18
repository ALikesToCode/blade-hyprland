import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: window
    required property var targetScreen
    required property var state
    property string mode: ""
    signal requestClose()

    readonly property date now: new Date()
    readonly property int firstDay: new Date(now.getFullYear(), now.getMonth(), 1).getDay()
    readonly property int daysInMonth: new Date(now.getFullYear(), now.getMonth() + 1, 0).getDate()

    screen: targetScreen
    visible: mode.length > 0
    focusable: true
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    implicitWidth: 440
    implicitHeight: mode === "calendar" ? 500 : 360
    anchors { top: true; right: true }
    margins { top: 62; right: 8 }
    WlrLayershell.namespace: "blade-dashboard"
    WlrLayershell.layer: WlrLayer.Overlay

    BladeColors { id: colors }

    Rectangle {
        anchors.fill: parent
        color: colors.background
        border.width: 1
        border.color: colors.border
        radius: 18

        Column {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 16

            Row {
                width: parent.width
                spacing: 10
                Text {
                    text: window.mode === "calendar" ? "Calendar" :
                          window.mode === "connections" ? "Connections" :
                          window.mode === "media" ? "Now playing" :
                          window.mode === "system" ? "System" : "Notifications"
                    color: colors.blue
                    font.family: "Noto Sans"
                    font.pixelSize: 20
                    font.weight: Font.Bold
                }
                Item { width: Math.max(0, parent.width - 180); height: 1 }
                Text {
                    text: "Esc"
                    color: colors.muted
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 11
                }
            }

            Column {
                visible: window.mode === "calendar"
                width: parent.width
                spacing: 14

                Text {
                    text: Qt.formatDateTime(window.now, "HH:mm")
                    color: colors.text
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 50
                    font.weight: Font.Bold
                }
                Text {
                    text: Qt.formatDateTime(window.now, "dddd, d MMMM yyyy")
                    color: colors.green
                    font.family: "Noto Sans"
                    font.pixelSize: 15
                }
                Rectangle { width: parent.width; height: 1; color: colors.border }
                Text {
                    text: Qt.formatDateTime(window.now, "MMMM yyyy")
                    color: colors.text
                    font.family: "Noto Sans"
                    font.pixelSize: 16
                    font.weight: Font.DemiBold
                }
                Grid {
                    id: calendarGrid
                    width: parent.width
                    columns: 7
                    spacing: 6
                    property real cellWidth: (width - spacing * 6) / 7

                    Repeater {
                        model: ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
                        delegate: Text {
                            required property string modelData
                            width: calendarGrid.cellWidth
                            height: 24
                            text: modelData
                            horizontalAlignment: Text.AlignHCenter
                            color: colors.muted
                            font.family: "Noto Sans"
                            font.pixelSize: 10
                        }
                    }

                    Repeater {
                        model: 42
                        delegate: Rectangle {
                            required property int index
                            readonly property int day: index - window.firstDay + 1
                            readonly property bool validDay: day > 0 && day <= window.daysInMonth
                            readonly property bool today: validDay && day === window.now.getDate()
                            width: calendarGrid.cellWidth
                            height: 36
                            radius: 9
                            color: today ? colors.blue : "transparent"
                            border.width: validDay && !today ? 1 : 0
                            border.color: colors.border
                            Text {
                                anchors.centerIn: parent
                                text: parent.validDay ? parent.day : ""
                                color: parent.today ? colors.background : colors.text
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 12
                                font.weight: parent.today ? Font.Bold : Font.Normal
                            }
                        }
                    }
                }
            }

            Column {
                visible: window.mode === "connections"
                width: parent.width
                spacing: 12
                Text { text: "Wi-Fi"; color: colors.muted; font.pixelSize: 12 }
                Text { text: state.wifi; color: state.wifiEnabled ? colors.green : colors.danger; font.pixelSize: 22; font.weight: Font.Bold }
                Row {
                    spacing: 10
                    ActionButton { icon: "󰤨"; label: "Manage Wi-Fi"; accent: colors.blue; onClicked: Quickshell.execDetached(["nm-connection-editor"]) }
                    ActionButton { icon: state.wifiEnabled ? "󰖪" : "󰖩"; label: state.wifiEnabled ? "Disable" : "Enable"; accent: colors.green; onClicked: Quickshell.execDetached([Quickshell.env("HOME") + "/.local/lib/blade-hyprland/action.sh", "wifi-toggle"]) }
                }
                Rectangle { width: parent.width; height: 1; color: colors.border }
                Text { text: "Bluetooth"; color: colors.muted; font.pixelSize: 12 }
                Text { text: state.bluetoothEnabled ? (state.bluetoothConnections + " connected") : "Disabled"; color: state.bluetoothEnabled ? colors.blue : colors.danger; font.pixelSize: 22; font.weight: Font.Bold }
                Row {
                    spacing: 10
                    ActionButton { icon: "󰂯"; label: "Manage devices"; accent: colors.blue; onClicked: Quickshell.execDetached(["blueman-manager"]) }
                    ActionButton { icon: "󰂲"; label: state.bluetoothEnabled ? "Disable" : "Enable"; accent: colors.green; onClicked: Quickshell.execDetached([Quickshell.env("HOME") + "/.local/lib/blade-hyprland/action.sh", "bluetooth-toggle"]) }
                }
            }

            Column {
                visible: window.mode === "media"
                width: parent.width
                spacing: 16
                Text {
                    width: parent.width
                    text: state.musicTitle.length ? state.musicTitle : "Nothing playing"
                    color: colors.text
                    font.pixelSize: 24
                    font.weight: Font.Bold
                    elide: Text.ElideRight
                }
                Text {
                    width: parent.width
                    text: state.musicArtist.length ? state.musicArtist : "Start music in any MPRIS player"
                    color: colors.muted
                    font.pixelSize: 14
                    elide: Text.ElideRight
                }
                Rectangle { width: parent.width; height: 1; color: colors.border }
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 16
                    ActionButton { icon: "󰒮"; compact: true; accent: colors.blue; onClicked: Quickshell.execDetached(["playerctl", "previous"]) }
                    ActionButton { icon: state.musicStatus === "Playing" ? "󰏤" : "󰐊"; label: state.musicStatus; accent: colors.green; active: true; onClicked: Quickshell.execDetached(["playerctl", "play-pause"]) }
                    ActionButton { icon: "󰒭"; compact: true; accent: colors.blue; onClicked: Quickshell.execDetached(["playerctl", "next"]) }
                }
            }

            Column {
                visible: window.mode === "system"
                width: parent.width
                spacing: 20
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 28
                    MetricRing { value: state.cpu; label: "CPU"; accent: colors.blue }
                    MetricRing { value: state.memory; label: "MEMORY"; accent: colors.green }
                    MetricRing { value: state.gpu; label: "GPU"; accent: colors.cyan }
                }
                Rectangle { width: parent.width; height: 1; color: colors.border }
                Row {
                    width: parent.width
                    spacing: 10
                    ActionButton { icon: "󰕾"; label: (state.muted ? "Muted" : state.volume + "%"); accent: colors.blue; onClicked: Quickshell.execDetached(["pavucontrol"]) }
                    ActionButton { visible: state.battery >= 0; icon: "󰁹"; label: state.battery + "% " + state.batteryState; accent: colors.green }
                }
                Text {
                    text: "RTX 5090 usage becomes available after the pending driver/kernel reboot."
                    visible: state.gpu === 0
                    color: colors.muted
                    font.pixelSize: 11
                    width: parent.width
                    wrapMode: Text.WordWrap
                }
            }

            Column {
                visible: window.mode === "notifications"
                width: parent.width
                spacing: 18
                Text {
                    text: state.notifications === 1 ? "1 notification" : state.notifications + " notifications"
                    color: state.notifications > 0 ? colors.green : colors.muted
                    font.pixelSize: 24
                    font.weight: Font.Bold
                }
                Text {
                    text: "Notification history and do-not-disturb are handled by the matching dark notification center."
                    color: colors.muted
                    width: parent.width
                    wrapMode: Text.WordWrap
                    font.pixelSize: 13
                }
                Row {
                    spacing: 10
                    ActionButton { icon: "󰂚"; label: "Open center"; accent: colors.blue; active: true; onClicked: Quickshell.execDetached(["swaync-client", "-t", "-sw"]) }
                    ActionButton { icon: "󰂛"; label: "Do not disturb"; accent: colors.green; onClicked: Quickshell.execDetached(["swaync-client", "-d", "-sw"]) }
                }
            }
        }
    }

    Shortcut {
        sequence: "Escape"
        enabled: window.visible
        onActivated: window.requestClose()
    }
}
