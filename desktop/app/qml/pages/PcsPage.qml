// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import app.nectarlink

// The other PCs this one can drive: what is paired, and how to add one.
//
// Pairing a PC is not like pairing a phone. A phone scans the QR code a PC
// shows, but two PCs have nothing to point at each other, and they are often
// on different networks. So this page leads with the device's own ID: it can
// be copied and sent however people already talk (a chat, a mail), and pasted
// on the other PC. The QR code is still here for the case both are on one
// desk.
Item {
    id: page
    property bool active: false
    visible: active

    readonly property bool windowShown: Window.window !== null
        && Window.window.visible
        && Window.window.visibility !== Window.Hidden
        && Window.window.visibility !== Window.Minimized

    /// The paired PCs, as rows of DeviceList: a phone's page is Home's.
    readonly property var pcs: {
        const out = []
        for (let i = 0; i < DeviceList.count; ++i) {
            const kind = DeviceList.roleAt(i, "kind")
            const os = DeviceList.roleAt(i, "os")
            if (kind === "desktop" || kind === "laptop"
                    || (kind === "unknown" && (os === "windows" || os === "macos" || os === "linux")))
                out.push({
                    id: DeviceList.deviceIdAt(i),
                    name: DeviceList.deviceNameAt(i),
                    online: DeviceList.roleAt(i, "online") === true,
                    kind: kind,
                    os: os
                })
        }
        return out
    }

    /// This PC's own ID, shown so people can read it out.
    readonly property string ownId: AppController.deviceId || ""
    /// The pairing link to send: the ID alone cannot start a pairing, the
    /// link carries the one-time secret and the addresses to try.
    readonly property string pairLink: Pairing.link || ""
    /// Six symbols standing for the same pairing, for reading out.
    readonly property string shortCode: Pairing.shortCode || ""
    /// Seconds left on the code on screen, for the "valid for" line.
    property int secondsLeft: 0
    /// How long a code lasts before the page makes a new one, in minutes.
    property int codeMinutes: 5
    readonly property bool linkCopied: copiedTimer.running
    /// The link lasts five minutes, so this page asks for one while it shows.
    readonly property bool hosting: Pairing.state === "hosting"

    function copyLink() {
        AppController.copyText(page.pairLink)
        copiedTimer.restart()
    }

    Timer {
        id: copiedTimer
        interval: 1600
    }

    // A link made on arrival, and another before the old one runs out: a
    // link nobody sends is worth nothing, and one that expired looks like
    // the feature is broken. The interval matches the 5 minutes the page
    // says, and the record's own TTL: a code that changes sooner than the
    // page claims is a code someone types after it stopped working.
    Timer {
        id: refreshLink
        interval: page.codeMinutes * 60 * 1000
        repeat: true
        running: page.active && page.windowShown
        triggeredOnStart: true
        onTriggered: Pairing.startShortCode()
    }

    Timer {
        interval: 1000
        repeat: true
        running: page.active && page.windowShown && page.pairLink.length > 0
        triggeredOnStart: true
        onTriggered: page.secondsLeft = Math.max(0, Math.round((Pairing.expiresAt - Date.now()) / 1000))
    }

    onActiveChanged: {
        if (!active) {
            refreshLink.stop()
            Pairing.endLink()
        }
    }

    Flickable {
        anchors.fill: parent
        contentWidth: width
        contentHeight: content.implicitHeight + 32
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        Column {
            id: content
            x: Theme.contentPadding
            width: parent.width - Theme.contentPadding * 2
            topPadding: 8
            spacing: 16

            // ---- Paired PCs ----
            Txt {
                text: qsTr("Your PCs")
                role: "headline"
                size: 17
            }

            Txt {
                visible: page.pcs.length === 0
                width: parent.width
                text: qsTr("No PC is paired yet. Add one below, then either can drive the other's screen and mouse.")
                role: "body"
                muted: true
                wrapMode: Text.WordWrap
            }

            Repeater {
                model: page.pcs

                delegate: Card {
                    required property var modelData
                    width: content.width
                    padding: 14

                    Row {
                        width: parent.width
                        spacing: 14

                        Avatar {
                            anchors.verticalCenter: parent.verticalCenter
                            width: 44; height: 44
                            iconPath: modelData.kind === "laptop" ? Icons.laptop : Icons.desktop
                        }

                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - 44 - 14 - connectButton.width - 14
                            spacing: 3

                            Txt {
                                text: modelData.name
                                role: "body"
                                elide: Text.ElideRight
                                width: parent.width
                            }
                            Txt {
                                width: parent.width
                                role: "bodySmall"
                                muted: true
                                elide: Text.ElideRight
                                text: modelData.online
                                    ? qsTr("Connected")
                                    : qsTr("Not connected")
                            }
                        }

                        Button {
                            id: connectButton
                            anchors.verticalCenter: parent.verticalCenter
                            text: qsTr("Control")
                            size: "sm"
                            enabled: modelData.online
                            onClicked: {
                                window.currentDeviceId = modelData.id
                                window.currentDeviceName = modelData.name
                                window.page = "home"
                            }
                        }
                    }
                }
            }

            // ---- Adding one ----
            Txt {
                text: qsTr("Add a PC")
                role: "headline"
                size: 17
                topPadding: 8
            }

            Card {
                width: content.width
                padding: 16

                Column {
                    width: parent.width
                    spacing: 12

                    Txt {
                        width: parent.width
                        text: qsTr("Copy this PC's pairing link and send it to the other one, however you two already talk. It works from another network.")
                        role: "body"
                        muted: true
                        wrapMode: Text.WordWrap
                    }

                    Button {
                        text: page.linkCopied ? qsTr("Link copied") : qsTr("Copy pairing link")
                        iconPath: Icons.clipboard
                        enabled: page.pairLink.length > 0
                        onClicked: page.copyLink()
                    }

                    // The six symbols, for reading out over a call: the shortest
                    // way to move a pairing from one PC to another.
                    Row {
                        width: parent.width
                        spacing: 12
                        visible: page.shortCode.length > 0

                        CodeDigits {
                            anchors.verticalCenter: parent.verticalCenter
                            code: page.shortCode.replace("-", "")
                        }
                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - 6 * 52 - 12
                            spacing: 4
                            Row {
                                spacing: 8
                                Button {
                                    text: codeCopied.running ? qsTr("Copied") : qsTr("Copy code")
                                    variant: "tonal"
                                    size: "sm"
                                    onClicked: {
                                        AppController.copyText(page.shortCode)
                                        codeCopied.restart()
                                    }
                                }
                                // A code nobody can read out is worth nothing, and
                                // one that changed a minute ago is worse: say when
                                // it changes, let this button change it now, and let
                                // the page say how long a code should last.
                                Button {
                                    text: qsTr("New code")
                                    variant: "ghost"
                                    size: "sm"
                                    enabled: page.pairLink.length > 0
                                    onClicked: Pairing.startShortCode()
                                }
                                // How long a code should last, chosen inline: four
                                // values need no menu, and a menu that opens over
                                // the digits hides the thing being set.
                                Row {
                                    spacing: 4
                                    Repeater {
                                        model: [1, 5, 15, 30]
                                        delegate: Button {
                                            required property int modelData
                                            text: qsTr("%1 min").arg(modelData)
                                            variant: page.codeMinutes === modelData ? "tonal" : "ghost"
                                            size: "sm"
                                            onClicked: page.codeMinutes = modelData
                                        }
                                    }
                                }
                            }
                            Timer { id: codeCopied; interval: 1600 }
                        }
                    }

                    Txt {
                        width: parent.width
                        visible: page.pairLink.length > 0
                        text: qsTr("Valid for %1:%2, then this page makes a new one. While it is valid, this PC accepts the pairing.")
                            .arg(Math.floor(page.secondsLeft / 60))
                            .arg(("0" + page.secondsLeft % 60).slice(-2))
                        role: "bodySmall"
                        muted: true
                        wrapMode: Text.WordWrap
                    }

                    Rectangle {
                        width: parent.width
                        height: linkRow.implicitHeight + 20
                        visible: page.pairLink.length > 0
                        radius: Theme.radiusMd
                        color: Theme.surfaceContainerLow
                        border.width: 1
                        border.color: Theme.outlineVariant

                        Row {
                            id: linkRow
                            anchors.fill: parent
                            anchors.margins: 10
                            spacing: 10

                            Txt {
                                width: parent.width
                                anchors.verticalCenter: parent.verticalCenter
                                text: page.pairLink
                                role: "code"
                                size: 10
                                wrapMode: Text.WrapAnywhere
                                maximumLineCount: 3
                                elide: Text.ElideRight
                            }
                        }
                    }

                    Divider { width: parent.width }

                    Txt {
                        width: parent.width
                        text: qsTr("On the other PC, open this page and paste the link into \"Add by ID\". It asks you to confirm a 6-digit code on both screens, the same as pairing a phone nearby.")
                        role: "bodySmall"
                        muted: true
                        wrapMode: Text.WordWrap
                    }

                    // Readable, for saying it out loud over a call.
                    Txt {
                        width: parent.width
                        visible: page.ownId.length > 0
                        text: qsTr("This PC's ID: %1").arg(page.ownId)
                        role: "caption"
                        muted: true
                        wrapMode: Text.WrapAnywhere
                    }

                    Button {
                        text: qsTr("Add by ID…")
                        iconPath: Icons.clipboard
                        onClicked: addByIdSheet.open()
                    }
                }
            }

            // The QR code, for two PCs on one desk: no typing.
            Card {
                width: content.width
                padding: 16

                Column {
                    width: parent.width
                    spacing: 10

                    Txt {
                        text: qsTr("Or scan a code")
                        role: "label"
                    }
                    Txt {
                        width: parent.width
                        text: qsTr("Only works when both PCs are on the same network. Show this code here and scan it there, or the other way round.")
                        role: "bodySmall"
                        muted: true
                        wrapMode: Text.WordWrap
                    }
                    Button {
                        text: qsTr("Show pairing code")
                        variant: "tonal"
                        onClicked: pairSheet.open()
                    }
                }
            }

            Item { width: 1; height: 8 }
        }
    }

    AddByIdSheet {
        id: addByIdSheet
        onPaired: window.page = "pcs"
    }

    PairSheet {
        id: pairSheet
    }
}
