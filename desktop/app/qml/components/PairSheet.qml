// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import app.nectarlink

// This PC's pairing link, as text and as a QR code.
//
// The text is what makes two PCs on different networks work: it can be sent
// however people already talk. The QR code is for the same-desk case.
Sheet {
    id: sheet
    cardWidth: 520

    readonly property string state_: Pairing.state
    readonly property string link: Pairing.link || ""
    readonly property string shortCode: Pairing.shortCode || ""

    onOpenedChanged: {
        if (opened)
            Pairing.startShortCode()
        else
            Pairing.cancel()
    }

    Column {
        width: parent.width
        spacing: 14

        Txt {
            text: qsTr("Pair with another PC")
            role: "headline"
        }

        Txt {
            width: parent.width
            text: qsTr("Send this to the other PC, or show the code for it to scan. It works from another network; a scan only works on this one.")
            role: "body"
            muted: true
            wrapMode: Text.WordWrap
        }

        // The six symbols: the fastest way when the two devices are apart.
        Column {
            width: parent.width
            spacing: 10
            visible: sheet.shortCode.length > 0

            Txt {
                text: qsTr("Or read out this code")
                role: "label"
            }
            CodeDigits {
                anchors.horizontalCenter: parent.horizontalCenter
                code: sheet.shortCode.replace("-", "")
            }
            Txt {
                width: parent.width
                text: qsTr("On the other PC, choose Paste a pairing link and type these six characters. They work from any network.")
                role: "bodySmall"
                muted: true
                wrapMode: Text.WordWrap
                horizontalAlignment: Text.AlignHCenter
            }
            Button {
                anchors.horizontalCenter: parent.horizontalCenter
                text: copiedCode.running ? qsTr("Copied") : qsTr("Copy code")
                variant: "tonal"
                size: "sm"
                onClicked: {
                    AppController.copyText(sheet.shortCode)
                    copiedCode.restart()
                }
            }
            Timer { id: copiedCode; interval: 1600 }

            Divider { width: parent.width }
        }

        // The link, to copy and send.
        Rectangle {
            width: parent.width
            height: 84
            radius: Theme.radiusMd
            color: Theme.surfaceContainerLow
            border.width: 1
            border.color: Theme.outlineVariant

            Row {
                anchors.fill: parent
                anchors.margins: 10
                spacing: 10

                Txt {
                    width: parent.width - copyLink.width - 10
                    anchors.verticalCenter: parent.verticalCenter
                    text: sheet.link.length > 0 ? sheet.link : qsTr("Starting…")
                    role: "code"
                    size: 11
                    wrapMode: Text.WrapAnywhere
                    elide: Text.ElideMiddle
                }
                Button {
                    id: copyLink
                    anchors.verticalCenter: parent.verticalCenter
                    text: copied.running ? qsTr("Copied") : qsTr("Copy")
                    variant: "tonal"
                    size: "sm"
                    enabled: sheet.link.length > 0
                    onClicked: {
                        AppController.copyText(sheet.link)
                        copied.restart()
                    }
                }
            }
        }

        Timer { id: copied; interval: 1600 }

        // The QR code, for two PCs on one desk.
        Item {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 220
            height: 220
            visible: sheet.link.length > 0

            Rectangle {
                anchors.fill: parent
                radius: Theme.radiusMd
                color: "white"
            }
            QrCode {
                anchors.fill: parent
                anchors.margins: 10
                path: Pairing.qrPath
                modules: Pairing.qrSize
                Accessible.name: qsTr("Pairing QR code")
            }
        }

        Txt {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: sheet.link.length > 0
            text: qsTr("Refreshes in %1 s").arg(Math.max(0, Math.round((Pairing.expiresAt - Date.now()) / 1000)))
            role: "caption"
            muted: true
        }

        Row {
            anchors.right: parent.right
            spacing: 10
            Button {
                variant: "text"
                text: qsTr("Close")
                onClicked: sheet.close()
            }
        }
    }
}
