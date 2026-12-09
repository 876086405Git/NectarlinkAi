// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import app.nectarlink

// Adding a PC by pasting its pairing link.
//
// A phone scans a QR code, but two PCs have nothing to point at each other,
// and they are often on different networks where nothing announces itself.
// The link carries everything the ceremony needs (which device, the one-time
// secret, the addresses to try), so pasting it is enough.
Sheet {
    id: sheet
    signal paired

    cardWidth: 520

    readonly property string state_: Pairing.state
    readonly property bool busy: state_ === "connecting" || state_ === "comparing" || state_ === "confirmed"

    onOpenedChanged: {
        if (opened) {
            linkField.text = ""
            linkField.forceActiveFocus()
        } else if (state_ !== "paired") {
            Pairing.cancel()
        }
    }

    // The link is a URL: whatever is pasted may have a trailing space or a
    // newline from a chat app.
    function clean(text) {
        return text.trim()
    }

    // A code may be typed with the group dash, in lower case, or with a space
    // where someone paused; the core accepts all of it.
    function cleanCode(text) {
        return text.trim()
    }

    Column {
        width: parent.width
        spacing: 14

        Txt {
            text: qsTr("Add a PC by ID")
            role: "headline"
        }

        Txt {
            width: parent.width
            text: qsTr("Paste the ID the other PC shows. It starts with nectarlink://pair.")
            role: "body"
            muted: true
            wrapMode: Text.WordWrap
        }

        // Six characters, when the other PC read its code out.
        Txt {
            text: qsTr("Or type its 6-character code")
            role: "label"
        }

        Row {
            width: parent.width
            spacing: 10

            Rectangle {
                width: parent.width - pairCode.width - 10
                height: 44
                radius: Theme.radiusMd
                color: Theme.surfaceContainerLow
                border.width: codeField.activeFocus ? 2 : 1
                border.color: codeField.activeFocus ? Theme.primary : Theme.outlineVariant

                Txt {
                    anchors.fill: parent
                    anchors.margins: 10
                    text: qsTr("K7M-2QX")
                    muted: true
                    visible: Theme.hintShown(codeField)
                }

                TextInput {
                    id: codeField
                    anchors.fill: parent
                    anchors.margins: 10
                    color: Theme.surfaceContent
                    font.family: Theme.fontMono
                    font.pixelSize: 16
                    selectionColor: Theme.primaryContainer
                    selectedTextColor: Theme.primaryContainerContent
                    maximumLength: 8
                    selectByMouse: true
                    clip: true
                    enabled: !sheet.busy
                    readOnly: sheet.busy
                    Accessible.name: qsTr("Pairing code")
                    onAccepted: {
                        if (sheet.cleanCode(codeField.text).length > 0)
                            Pairing.joinShortCode(sheet.cleanCode(codeField.text))
                    }
                }
            }

            Button {
                id: pairCode
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Pair")
                enabled: !sheet.busy && sheet.cleanCode(codeField.text).length > 0
                onClicked: Pairing.joinShortCode(sheet.cleanCode(codeField.text))
            }
        }

        Divider { width: parent.width }

        Rectangle {
            width: parent.width
            height: 96
            radius: Theme.radiusMd
            color: Theme.surfaceContainerLow
            border.width: 1
            border.color: linkField.activeFocus ? Theme.primary : Theme.outlineVariant

            TextEdit {
                id: linkField
                anchors.fill: parent
                anchors.margins: 10
                color: Theme.surfaceContent
                font.family: Theme.fontMono
                font.pixelSize: 12
                wrapMode: TextEdit.WrapAnywhere
                selectByMouse: true
                readOnly: sheet.busy
                enabled: !sheet.busy
                Accessible.name: qsTr("Pairing ID")
                Text {
                    anchors.fill: parent
                    visible: Theme.hintShown(linkField)
                    text: qsTr("nectarlink://pair?…")
                    color: Theme.surfaceContentVariant
                    font: linkField.font
                    opacity: 0.6
                }
            }
        }

        // What the ceremony says while it runs.
        Txt {
            width: parent.width
            visible: sheet.state_ === "connecting"
            text: qsTr("Reaching the other PC…")
            role: "bodySmall"
            muted: true
        }
        Txt {
            width: parent.width
            visible: sheet.state_ === "comparing" || sheet.state_ === "confirmed"
            text: qsTr("Make sure both PCs show the same 6-digit code.")
            role: "bodySmall"
            muted: true
            wrapMode: Text.WordWrap
        }
        CodeDigits {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: sheet.state_ === "comparing" || sheet.state_ === "confirmed"
            code: Pairing.code
        }
        Txt {
            width: parent.width
            visible: sheet.state_ === "paired"
            text: qsTr("%1 is paired with this PC.").arg(Pairing.peerName)
            role: "body"
            color: Theme.primary
            wrapMode: Text.WordWrap
        }
        Txt {
            width: parent.width
            visible: sheet.state_ === "failed"
            text: {
                switch (Pairing.failure) {
                case "unreachable":
                    return qsTr("Couldn't reach that PC. Check the ID is complete and that both PCs are online.")
                case "rejected":
                    return qsTr("The codes didn't match, so nothing was paired.")
                case "declined":
                    return qsTr("Pairing was declined on one of the PCs.")
                case "not_pairing":
                    return qsTr("That PC isn't ready to pair. Open its Add a PC page, then try again.")
                case "expired":
                    return qsTr("That ID has expired. Ask the other PC for a new one.")
                default:
                    return qsTr("Pairing didn't work.")
                }
            }
            role: "bodySmall"
            color: Theme.error
            wrapMode: Text.WordWrap
        }

        Row {
            anchors.right: parent.right
            spacing: 10

            Button {
                variant: "text"
                text: sheet.state_ === "paired" ? qsTr("Done") : qsTr("Cancel")
                onClicked: {
                    if (sheet.state_ === "paired")
                        sheet.paired()
                    sheet.close()
                }
            }
            // The code check is answered here too, so the sheet is the whole
            // ceremony rather than handing people to another screen.
            Row {
                spacing: 10
                visible: sheet.state_ === "comparing"
                Button {
                    variant: "outline"
                    text: qsTr("They don't match")
                    onClicked: Pairing.confirm(false)
                }
                Button {
                    text: qsTr("Codes match")
                    onClicked: Pairing.confirm(true)
                }
            }
            Button {
                visible: !sheet.busy && sheet.state_ !== "paired"
                text: qsTr("Pair")
                enabled: sheet.clean(linkField.text).length > 0
                onClicked: Pairing.pairWithLink(sheet.clean(linkField.text))
            }
        }
    }
}
