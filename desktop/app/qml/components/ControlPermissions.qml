// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import app.nectarlink

// What another device may do to this PC, one switch at a time.
//
// The Settings page used to offer a single "Remote mouse, keyboard & Deck"
// switch, so letting someone move the pointer also let them type, and there
// was no way to say "look but do not touch". Each line here is one thing
// that can be allowed on its own, and each carries the limit that applies
// while it is on.
//
// A switch is only offered for a device that is actually paired, because a
// permission granted to nobody is a setting that looks on and does nothing.
Column {
    id: root

    /// The device these permissions are for.
    required property string deviceId
    /// Its name, for the headings.
    required property string deviceName
    /// What the core says is on now, as `AppController.deviceToggles`.
    required property var toggles
    /// Called with (toggle name, on).
    signal toggleRequested(string name, bool on)

    spacing: 4

    /// The permission, the toggle the core knows, and what it allows.
    readonly property var entries: [
        { toggle: "remote_input", title: qsTr("Remote mouse"),
          description: qsTr("Move this PC's pointer and click.") },
        { toggle: "remote_input", title: qsTr("Remote keyboard"),
          description: qsTr("Type on this PC and use shortcuts.") },
        { toggle: "pc_mirror", title: qsTr("Share this screen"),
          description: qsTr("Let %1 see this PC's screen.").arg(root.deviceName) },
        { toggle: "clipboard", title: qsTr("Clipboard"),
          description: qsTr("Copied text and pictures, both ways.") },
        { toggle: "files", title: qsTr("Files"),
          description: qsTr("Send and receive files.") },
        { toggle: "links", title: qsTr("Open links"),
          description: qsTr("Links it sends open in this PC's browser.") }
    ]

    /// Whether the core has that toggle on for this device.
    function isOn(toggle) {
        for (let i = 0; i < root.toggles.length; ++i) {
            const t = root.toggles[i]
            if (t.name === toggle)
                return t.on === true
        }
        return false
    }

    Repeater {
        model: root.entries

        delegate: Rectangle {
            required property var modelData
            width: root.width
            height: 62
            radius: Theme.radiusMd
            color: "transparent"

            Column {
                anchors.left: parent.left
                anchors.right: toggleSwitch.left
                anchors.verticalCenter: parent.verticalCenter
                anchors.rightMargin: 12
                spacing: 2
                Txt {
                    width: parent.width
                    role: "label"
                    text: modelData.title
                    elide: Text.ElideRight
                }
                Txt {
                    width: parent.width
                    role: "caption"
                    muted: true
                    text: modelData.description
                    wrapMode: Text.WordWrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                }
            }

            Toggle {
                id: toggleSwitch
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                label: modelData.title
                checked: root.isOn(modelData.toggle)
                onToggled: function (on) { root.toggleRequested(modelData.toggle, on) }
            }
        }
    }

    // Said once, under the switches, rather than repeated on every line.
    Txt {
        width: parent.width
        topPadding: 8
        role: "caption"
        muted: true
        wrapMode: Text.WordWrap
        text: qsTr("These apply to %1 only. Turning everything off stops it from doing anything here.")
              .arg(root.deviceName)
    }
}