import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: root
    property real cpu: 0
    property real memory: 0
    property real gpu: 0
    property int volume: 0
    property bool muted: false
    property string wifi: "Offline"
    property bool wifiEnabled: false
    property bool bluetoothEnabled: false
    property int bluetoothConnections: 0
    property int battery: -1
    property string batteryState: ""
    property string musicTitle: ""
    property string musicArtist: ""
    property string musicStatus: "Stopped"
    property int notifications: 0
    property int workspace: 1
    property string activeTitle: "Desktop"
    property bool ready: false

    width: 0
    height: 0
    visible: false

    function refresh() {
        if (!statusProcess.running)
            statusProcess.running = true;
    }

    Process {
        id: statusProcess
        command: [Quickshell.env("HOME") + "/.local/lib/blade-hyprland/status-json.sh"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const data = JSON.parse(text);
                    root.cpu = data.cpu ?? 0;
                    root.memory = data.memory ?? 0;
                    root.gpu = data.gpu ?? 0;
                    root.volume = data.volume ?? 0;
                    root.muted = data.muted ?? false;
                    root.wifi = data.wifi || "Offline";
                    root.wifiEnabled = data.wifi_enabled ?? false;
                    root.bluetoothEnabled = data.bluetooth_enabled ?? false;
                    root.bluetoothConnections = data.bluetooth_connections ?? 0;
                    root.battery = data.battery ?? -1;
                    root.batteryState = data.battery_state || "";
                    root.musicTitle = data.music_title || "";
                    root.musicArtist = data.music_artist || "";
                    root.musicStatus = data.music_status || "Stopped";
                    root.notifications = data.notifications ?? 0;
                    root.workspace = data.workspace ?? 1;
                    root.activeTitle = data.active_title || "Desktop";
                    root.ready = true;
                } catch (error) {
                    console.warn("Blade status parse failed:", error);
                }
            }
        }
    }

    Timer {
        interval: 3000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
}

