// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import app.nectarlink

// Another PC's apps, as square cards, each with its real icon.
//
// Tapping one starts it on that PC. The far PC's own "Share PC apps"
// setting decides whether any of this is answered at all.
Item {
    id: root

    /// The PC whose apps these are.
    property string deviceId
    property string deviceName
    /// Entries, from `AppController.pcAppsFor`.
    property var entries: []
    property bool loading: false
    property string error: ""

    signal openApp(string target)

    function refresh() {
        root.loading = true
        root.error = ""
        AppController.pcApps(root.deviceId)
    }

    onDeviceIdChanged: if (root.deviceId.length > 0) root.refresh()
    Component.onCompleted: if (root.deviceId.length > 0) root.refresh()

    // Every answer bumps the revision: read the one for this PC.
    Connections {
        target: AppController
        function onPcAppsRevisionChanged() {
            // The core hands back JSON text, not a list.
            root.entries = JSON.parse(AppController.pcAppsFor(root.deviceId) || "[]")
            root.error = AppController.pcAppsError(root.deviceId)
            root.loading = false
        }
    }

    // The first letter, for an app whose PC sent no icon.
    function initial(name) {
        return name && name.length > 0 ? name.charAt(0).toUpperCase() : "?"
    }

    Column {
        width: parent.width
        spacing: Theme.gutter

        Txt {
            width: parent.width
            role: "bodySmall"
            muted: true
            wrapMode: Text.WordWrap
            visible: root.loading
            text: qsTr("Asking %1 for its apps\u2026").arg(root.deviceName)
        }

        Card {
            width: parent.width
            visible: root.error.length > 0
            Txt {
                width: parent.width
                role: "bodySmall"
                wrapMode: Text.WordWrap
                text: root.error === "denied"
                      ? qsTr("%1 has not allowed its apps to be browsed. Turn on Share PC apps there.").arg(root.deviceName)
                      : (root.error === "unsupported"
                         ? qsTr("%1 does not share its apps.").arg(root.deviceName)
                         : qsTr("Could not read that PC\u2019s apps."))
            }
        }

        Txt {
            width: parent.width
            role: "bodySmall"
            muted: true
            wrapMode: Text.WordWrap
            visible: !root.loading && root.error.length === 0 && root.entries.length === 0
            text: qsTr("%1 has no apps to show.").arg(root.deviceName)
        }

        // ---- The apps, as square cards ----
        Grid {
            width: parent.width
            visible: root.entries.length > 0
            columns: Math.max(3, Math.floor(width / 132))
            spacing: 12

            Repeater {
                model: root.entries
                delegate: Item {
                    required property var modelData
                    width: (parent.width - parent.spacing * (parent.columns - 1)) / parent.columns
                    // Square, so a grid of icons reads as one.
                    height: width

                    Card {
                        anchors.fill: parent
                        padding: 10

                        Column {
                            width: parent.width
                            spacing: 8

                            // The real icon, or the app's first letter.
                            Rectangle {
                                anchors.horizontalCenter: parent.horizontalCenter
                                width: Math.min(parent.width, 56)
                                height: width
                                radius: Theme.radiusMd
                                color: modelData.icon ? "transparent" : Theme.primaryContainer

                                Image {
                                    anchors.fill: parent
                                    visible: !!modelData.icon
                                    source: modelData.icon ? ("data:image/png;base64," + modelData.icon) : ""
                                    fillMode: Image.PreserveAspectFit
                                    asynchronous: true
                                    smooth: true
                                    mipmap: true
                                }
                                Txt {
                                    anchors.centerIn: parent
                                    visible: !modelData.icon
                                    role: "title"
                                    text: root.initial(modelData.name)
                                    color: Theme.primaryContainerContent
                                }
                            }

                            Txt {
                                width: parent.width
                                role: "caption"
                                horizontalAlignment: Text.AlignHCenter
                                wrapMode: Text.WordWrap
                                maximumLineCount: 2
                                elide: Text.ElideRight
                                text: modelData.name
                            }
                        }
                    }

                    // A TapHandler: the sheet puts its content in a
                    // Flickable, where a MouseArea never sees the press.
                    TapHandler {
                        onTapped: root.openApp(modelData.target)
                    }
                    HoverHandler { cursorShape: Qt.PointingHandCursor }
                }
            }
        }
    }
}
