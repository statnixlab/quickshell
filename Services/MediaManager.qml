pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Mpris
import org.kde.plasma.workspace.dbus as DBus

Item {
    id: root

    // 获取所有可用的播放器数组
    readonly property list<MprisPlayer> list: Mpris.players.values

    // 保存用户手动指定的播放器
    property var manualActive: null

    // 核心计算逻辑：优先手动指定 -> 正在播放的 -> 列表第一个 -> null
    readonly property MprisPlayer active: {
        if (manualActive)
            return manualActive;
        for (let i = 0; i < list.length; i++) {
            if (list[i].isPlaying)
                return list[i];
        }
        return list.length > 0 ? list[0] : null;
    }

    property real currentPosition: 0
    readonly property string service: active?.dbusName ?? ""
    readonly property bool samplePosition: service.startsWith("org.mpris.MediaPlayer2.splayer.") || service
                                           === "org.mpris.MediaPlayer2.splayer"
    property int positionGeneration: 0
    property bool readingPosition: false

    function resetPosition() {
        ++positionGeneration;
        readingPosition = false;
        currentPosition = 0;
        refreshPosition();
    }

    function refreshPosition() {
        const player = root.active;
        if (!root.samplePosition) {
            root.currentPosition = player ? Math.max(0, Number(player.position) || 0) : 0;
            return;
        }
        if (root.readingPosition)
            return;
        // SPlayer can remain Playing while its audio is buffering. Read its
        // reported playhead instead of advancing Quickshell's local estimate.
        const generation = root.positionGeneration;
        root.readingPosition = true;
        DBus.SessionBus.asyncCall({
                                      service: root.service,
                                      path: "/org/mpris/MediaPlayer2",
                                      iface: "org.freedesktop.DBus.Properties",
                                      member: "Get",
                                      arguments: ["org.mpris.MediaPlayer2.Player", "Position"]
                                  }, reply => {
                                      if (generation !== root.positionGeneration)
                                          return;
                                      root.readingPosition = false;
                                      const seconds = Number(reply.value) / 1000000;
                                      if (Number.isFinite(seconds) && seconds >= 0)
                                          root.currentPosition = seconds;
                                  }, () => {
                                      if (generation === root.positionGeneration)
                                          root.readingPosition = false;
                                  });
    }

    onServiceChanged: root.resetPosition()

    Timer {
        interval: 250
        repeat: true
        triggeredOnStart: true
        running: root.active !== null
        onTriggered: {
            if (!root.samplePosition)
                root.active.positionChanged();
            root.refreshPosition();
        }
    }

    Connections {
        target: root.active
        ignoreUnknownSignals: true

        function onPositionChanged() {
            root.refreshPosition();
        }
        function onUniqueIdChanged() {
            root.resetPosition();
        }
        function onLengthChanged() {
            root.refreshPosition();
        }
    }

    // 监听底层状态：如果用户手动指定的播放器被彻底关掉（进程结束），则清空手动状态，让系统重新接管
    Connections {
        target: Mpris.players
        function onValuesChanged() {
            if (root.manualActive) {
                let stillExists = false;
                for (let i = 0; i < Mpris.players.values.length; i++) {
                    if (Mpris.players.values[i] === root.manualActive) {
                        stillExists = true;
                        break;
                    }
                }
                if (!stillExists)
                    root.manualActive = null;
            }
        }
    }

    // 辅助函数：将乱七八糟的底层进程名清洗为美观的名称
    function getIdentity(player) {
        if (!player || !player.identity)
            return qsTr("No media");
        let name = player.identity.toLowerCase();

        if (name.includes("chrome") || name.includes("chromium"))
            return qsTr("Browser");
        if (name.includes("firefox"))
            return "Firefox";
        if (name.includes("spotify"))
            return "Spotify";
        if (name.includes("vlc"))
            return "VLC";
        if (name.includes("edge"))
            return "Edge";

        return player.identity;
    }
}
