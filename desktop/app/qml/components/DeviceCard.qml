// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import app.nectarlink

// One paired PC, as a card: who it is, how well it is reached, and every
// thing this PC can do to it, in one place.
//
// The page used to put the name in a row and the actions in tiles below it,
// so "how is this connection doing" and "what can I do" were two different
// places. A card answers both at a glance, and the tiles keep their own
// availability rules: a tile whose feature is not available still says why.
Card {
    id: card

    /// The device this card is about, from `DeviceList`.
    required property string deviceId
    required property string name
    required property string kind
    required property bool online
    /// "lan", "relay" or empty.
    required property string path
    /// Round trip in milliseconds, or -1 when not measured.
    required property int rttMs
    required property int battery
    required property bool charging
    required property real lastSeen
    required property bool reconnect

    /// How to ask the core what this device can do, from the page.
    required property var featureOf
    /// Opens the remote assistance window.
    signal controlRequested
    /// Starts or stops ringing this PC.
    signal ringRequested(bool on)
    /// Asks for files to send.
    signal sendFilesRequested
    signal sendClipboardRequested
    signal openLinkRequested
    /// Opens this PC's disks and folders.
    signal browseFilesRequested
    /// Opens this PC's installed apps.
    signal browseAppsRequested

    readonly property bool ringing: AppController.ringingDevices.includes(card.deviceId)
    readonly property var screenFeature: featureOf(card.deviceId, "pc.screen")
    readonly property var filesFeature: featureOf(card.deviceId, "pc.files")
    readonly property var clipboardFeature: featureOf(card.deviceId, "pc.clipboard")
    readonly property var linkFeature: featureOf(card.deviceId, "pc.links")
    readonly property var ringFeature: featureOf(card.deviceId, "pc.ring")

    /// The state word alone: "Connected", "Away", "Offline". The numbers and
    /// the path come after it, so the line reads once and does not repeat.
    readonly property string stateText: {
        if (!card.online) {
            if (!card.reconnect)
                return qsTr("Not reconnecting")
            return card.lastSeen > 0
                ? qsTr("Offline · %1").arg(card.relativeTime(card.lastSeen))
                : qsTr("Offline")
        }
        return card.path === "relay" ? qsTr("Away") : qsTr("Connected")
    }

    /// The path in words, for the line under the name.
    readonly property string pathText: {
        if (!card.online)
            return ""
        return card.path === "relay" ? qsTr("via relay") : qsTr("direct")
    }

    /// A rough quality reading: a direct path under 5 ms is as good as it
    /// gets, a relay is not. Unknown rather than a guess when offline.
    readonly property int qualityPercent: {
        if (!card.online)
            return -1
        if (card.path === "relay")
            return card.rttMs >= 1 && card.rttMs < 150 ? 70 : 50
        if (card.rttMs < 0)
            return 100
        if (card.rttMs < 5)
            return 100
        if (card.rttMs < 30)
            return 95
        if (card.rttMs < 80)
            return 85
        return 70
    }

    Column {
        width: parent.width
        spacing: 12

        // ---- Who it is, and how well it is reached ----
        Row {
            width: parent.width
            spacing: 16

            Rectangle {
                width: 56
                height: 56
                radius: 16
                color: Theme.primaryContainer
                Icon {
                    anchors.centerIn: parent
                    name: card.kind === "laptop" ? Icons.laptop : Icons.desktop
                    size: 32
                    color: Theme.primaryContainerContent
                }
            }

            Column {
                width: parent.width - 72
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4
                Txt {
                    width: parent.width
                    role: "title"
                    text: card.name
                    elide: Text.ElideRight
                }
                Txt {
                    width: parent.width
                    role: "bodySmall"
                    muted: true
                    elide: Text.ElideRight
                    text: {
                        const parts = [card.stateText]
                        if (card.online && card.rttMs >= 1)
                            parts.push(qsTr("%1 ms").arg(card.rttMs))
                        if (card.pathText.length > 0)
                            parts.push(card.pathText)
                        if (card.online && card.battery >= 0
                                && card.featureOf(card.deviceId, "pc.battery").state === "available")
                            parts.push(card.charging ? qsTr("battery %1%, charging").arg(card.battery)
                                                     : qsTr("battery %1%").arg(card.battery))
                        return parts.join(" · ")
                    }
                }
            }
        }

        // ---- What this PC can do to it ----
        Flow {
            width: parent.width
            spacing: 10

            ActionChip {
                title: qsTr("Send files")
                iconPath: Icons.send
                feature: card.filesFeature
                onClicked: card.sendFilesRequested()
            }
            ActionChip {
                title: qsTr("Send clipboard")
                iconPath: Icons.clipboard
                feature: card.clipboardFeature
                onClicked: card.sendClipboardRequested()
            }
            ActionChip {
                title: qsTr("Open link")
                iconPath: Icons.openExternal
                feature: card.linkFeature
                onClicked: card.openLinkRequested()
            }
            ActionChip {
                title: qsTr("Browse files")
                iconPath: Icons.folder
                feature: card.filesFeature
                onClicked: card.browseFilesRequested()
            }
            ActionChip {
                title: qsTr("Open apps")
                iconPath: Icons.apps
                feature: card.filesFeature
                onClicked: card.browseAppsRequested()
            }
            ActionChip {
                title: card.ringing ? qsTr("Stop ringing") : qsTr("Ring PC")
                iconPath: Icons.ring
                feature: card.ringFeature
                active: card.ringing
                onClicked: card.ringRequested(!card.ringing)
            }
            ActionChip {
                title: qsTr("Control %1").arg(card.name)
                iconPath: Icons.mirror
                feature: card.screenFeature
                /// The far PC has to allow its screen to be shared, and
                /// say so plainly rather than looking broken.
                hint: card.screenFeature.state === "locked"
                      ? qsTr("Allow screen sharing on %1").arg(card.name)
                      : (card.screenFeature.state === "unsupported"
                         ? qsTr("%1 cannot share its screen").arg(card.name)
                         : "")
                onClicked: card.controlRequested()
            }
        }
    }
}