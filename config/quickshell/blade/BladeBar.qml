import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

Variants {
    model: Quickshell.screens

    delegate: Component {
        PanelWindow {
            id: bar
            required property var modelData
            property string activePanel: ""
            property date now: new Date()

            function togglePanel(name) {
                activePanel = activePanel === name ? "" : name;
            }

            screen: modelData
            anchors { top: true; left: true; right: true }
            margins { top: 8; left: 8; right: 8 }
            height: 44
            exclusiveZone: 54
            color: "transparent"
            WlrLayershell.namespace: "blade-bar"
            WlrLayershell.layer: WlrLayer.Top

            BladeColors { id: colors }
            BladeState { id: systemState }

            Timer {
                interval: 1000
                running: true
                repeat: true
                onTriggered: bar.now = new Date()
            }

            Rectangle {
                anchors.fill: parent
                color: colors.background
                border.width: 1
                border.color: colors.border
                radius: 14

                Row {
                    anchors.left: parent.left
                    anchors.leftMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 6

                    Rectangle {
                        width: 34
                        height: 34
                        radius: 10
                        color: logoMouse.containsMouse ? colors.elevated : "transparent"
                        Image {
                            anchors.centerIn: parent
                            width: 26
                            height: 26
                            fillMode: Image.PreserveAspectFit
                            source: "file://" + Quickshell.env("HOME") + "/.local/share/blade-hyprland/branding/a-candy-icon.png"
                        }
                        MouseArea {
                            id: logoMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Quickshell.execDetached(["rofi", "-show", "drun", "-config", Quickshell.env("HOME") + "/.config/rofi/blade-hyprland/config.rasi"])
                        }
                    }

                    Repeater {
                        model: 10
                        delegate: Rectangle {
                            required property int index
                            readonly property int workspaceId: index + 1
                            width: 27
                            height: 28
                            radius: 8
                            color: systemState.workspace === workspaceId ? colors.blue : (workspaceMouse.containsMouse ? colors.elevated : "transparent")
                            Text {
                                anchors.centerIn: parent
                                text: parent.workspaceId === 10 ? "0" : parent.workspaceId
                                color: systemState.workspace === parent.workspaceId ? colors.background : colors.muted
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 11
                                font.weight: Font.Bold
                            }
                            MouseArea {
                                id: workspaceMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Quickshell.execDetached(["hyprctl", "dispatch", "workspace", parent.workspaceId.toString()])
                            }
                        }
                    }

                    Rectangle { width: 1; height: 22; color: colors.border }
                    Text {
                        width: 360
                        text: systemState.activeTitle
                        color: colors.muted
                        elide: Text.ElideRight
                        font.family: "Noto Sans"
                        font.pixelSize: 12
                    }
                }

                ActionButton {
                    anchors.centerIn: parent
                    icon: "󰥔"
                    label: Qt.formatDateTime(bar.now, "HH:mm  ·  ddd dd MMM")
                    accent: colors.blue
                    active: bar.activePanel === "calendar"
                    onClicked: bar.togglePanel("calendar")
                }

                Row {
                    anchors.right: parent.right
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 3

                    ActionButton {
                        visible: systemState.musicTitle.length > 0
                        icon: systemState.musicStatus === "Playing" ? "󰎆" : "󰏤"
                        label: systemState.musicTitle.length > 18 ? systemState.musicTitle.slice(0, 18) + "…" : systemState.musicTitle
                        accent: colors.green
                        active: bar.activePanel === "media"
                        onClicked: bar.togglePanel("media")
                    }
                    ActionButton {
                        icon: systemState.wifiEnabled ? "󰤨" : "󰤭"
                        label: systemState.wifi
                        accent: systemState.wifiEnabled ? colors.green : colors.danger
                        active: bar.activePanel === "connections"
                        onClicked: bar.togglePanel("connections")
                    }
                    ActionButton {
                        icon: systemState.bluetoothEnabled ? "󰂯" : "󰂲"
                        label: systemState.bluetoothConnections > 0 ? systemState.bluetoothConnections.toString() : ""
                        compact: systemState.bluetoothConnections === 0
                        accent: colors.blue
                        active: bar.activePanel === "connections"
                        onClicked: bar.togglePanel("connections")
                    }
                    ActionButton {
                        icon: systemState.muted ? "󰖁" : "󰕾"
                        label: systemState.muted ? "" : systemState.volume + "%"
                        compact: systemState.muted
                        accent: colors.blue
                        onClicked: Quickshell.execDetached(["pavucontrol"])
                    }
                    ActionButton {
                        visible: systemState.battery >= 0
                        icon: systemState.batteryState === "Charging" ? "󰂄" : "󰁹"
                        label: systemState.battery + "%"
                        accent: colors.green
                        onClicked: bar.togglePanel("system")
                    }
                    MetricRing { compact: true; value: systemState.cpu; label: "CPU"; accent: colors.blue; onClicked: bar.togglePanel("system") }
                    MetricRing { compact: true; value: systemState.memory; label: "MEM"; accent: colors.green; onClicked: bar.togglePanel("system") }
                    MetricRing { compact: true; value: systemState.gpu; label: "GPU"; accent: colors.cyan; onClicked: bar.togglePanel("system") }
                    ActionButton {
                        icon: systemState.notifications > 0 ? "󰂚" : "󰂜"
                        label: systemState.notifications > 0 ? systemState.notifications.toString() : ""
                        compact: systemState.notifications === 0
                        accent: systemState.notifications > 0 ? colors.green : colors.blue
                        active: bar.activePanel === "notifications"
                        onClicked: bar.togglePanel("notifications")
                    }
                }
            }

            BladeDashboard {
                targetScreen: bar.screen
                state: systemState
                mode: bar.activePanel
                onRequestClose: bar.activePanel = ""
            }
        }
    }
}

