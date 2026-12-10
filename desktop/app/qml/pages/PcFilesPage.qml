// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import app.nectarlink

// Another PC's disks, as cards, and the folders inside them.
//
// A viewer starts at the drives: each one is a card with how full it is, so
// "where is the space" is answered before opening anything. Going into a
// drive lists its folders and files, and the breadcrumb walks back up. Reads
// go through the storage service, so the far PC's own Share PC storage switch
// decides whether any of this is answered at all.
Item {
    id: root

    /// The PC whose disks these are.
    property string deviceId
    property string deviceName
    /// "" is the drive list; otherwise a path like "C:/Users".
    property string path: ""
    /// Entries of `path`, from `AppController.pcFiles`.
    property var entries: []
    property bool loading: false
    property string error: ""

    signal openPath(string path)
    /// A file the person picked to send to the folder being looked at.
    signal uploadRequested()
    signal uploadPicked(string localPath)

    /// The full path of `name` inside the folder being looked at.
    function fullPath(name) {
        return root.path.length === 0 ? name : root.path + "/" + name
    }

    /// Brings `name` from the other PC to this one.
    function download(name) {
        AppController.pcFileDownload(root.deviceId, root.fullPath(name))
    }

    function refresh() {
        root.loading = true
        root.error = ""
        AppController.pcFiles(root.deviceId, root.path)
    }

    /// The path split into breadcrumb steps: [ { label, path } ].
    // The sheet's title already says whose disks these are, so the first
    // step is the drive list itself, not the PC again.
    readonly property var crumbs: {
        const out = [{ label: qsTr("Disks"), path: "" }]
        if (root.path.length === 0)
            return out
        const parts = root.path.split("/")
        let so_far = ""
        for (let i = 0; i < parts.length; ++i) {
            so_far = so_far.length === 0 ? parts[i] : so_far + "/" + parts[i]
            out.push({ label: parts[i], path: so_far })
        }
        return out
    }

    // The sheet is built with the app, before it knows which PC it is for:
    // ask again whenever the PC or the folder changes.
    onDeviceIdChanged: if (root.deviceId.length > 0) root.refresh()
    onPathChanged: if (root.deviceId.length > 0) root.refresh()
    Component.onCompleted: if (root.deviceId.length > 0) root.refresh()

    // Every answer bumps the revision, whichever folder it was for: this
    // reads the one it asked for and ignores the rest.
    Connections {
        target: AppController
        function onPcFilesRevisionChanged() {
            // The core hands back JSON text, not a list.
            root.entries = JSON.parse(AppController.pcFilesFor(root.deviceId, root.path) || "[]")
            root.error = AppController.pcFilesError(root.deviceId, root.path)
            root.loading = false
        }
    }

    Column {
        width: parent.width
        spacing: Theme.gutter

        // ---- Where we are, and what can be put here ----
        // An Item, not a Row: a Row lays its children out itself, so the
        // upload button could not sit at the right end.
        Item {
            width: parent.width
            height: Math.max(crumbRow.height, uploadHere.height)

            Row {
                id: crumbRow
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4

                Repeater {
                    model: root.crumbs
                    delegate: Row {
                        required property var modelData
                        required property int index
                        spacing: 4
                        Txt {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: index > 0
                            text: "/"
                            role: "bodySmall"
                            muted: true
                        }
                        Button {
                            variant: "text"
                            size: "sm"
                            text: modelData.label
                            onClicked: root.openPath(modelData.path)
                        }
                    }
                }
            }

            // A file goes into the folder being looked at, not Downloads:
            // that is the difference from Send files.
            Button {
                id: uploadHere
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                variant: "text"
                size: "sm"
                text: qsTr("Upload here")
                visible: root.deviceId.length > 0
                onClicked: root.uploadRequested()
            }
        }

        // ---- A problem, said plainly ----
        Card {
            width: parent.width
            visible: root.error.length > 0
            Txt {
                width: parent.width
                role: "bodySmall"
                wrapMode: Text.WordWrap
                text: root.error === "denied"
                      ? qsTr("%1 has not allowed its files to be browsed. Turn on Share PC storage there.").arg(root.deviceName)
                      : (root.error === "not_found"
                         ? qsTr("That folder is not there any more.")
                         : qsTr("Could not read that folder."))
            }
        }

        // ---- The drives, as cards ----
        Grid {
            width: parent.width
            visible: root.path.length === 0 && root.entries.length > 0
            columns: width > 720 ? 3 : (width > 460 ? 2 : 1)
            spacing: 12

            Repeater {
                model: root.path.length === 0 ? root.entries : []
                delegate: Card {
                    required property var modelData
                    width: (parent.width - parent.spacing * (parent.columns - 1)) / parent.columns
                    padding: 16

                    Column {
                        width: parent.width
                        spacing: 10

                        Row {
                            width: parent.width
                            spacing: 12
                            Rectangle {
                                width: 44; height: 44; radius: 12
                                color: Theme.primaryContainer
                                Icon {
                                    anchors.centerIn: parent
                                    name: Icons.hardDrive
                                    size: 24
                                    color: Theme.primaryContainerContent
                                }
                            }
                            Column {
                                // The icon's 44 plus the row's spacing, named
                                // rather than added up by hand.
                                width: parent.width - 44 - parent.spacing
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 2
                                Txt {
                                    width: parent.width
                                    role: "title"
                                    text: modelData.name + ":"
                                    elide: Text.ElideRight
                                }
                                Txt {
                                    width: parent.width
                                    role: "caption"
                                    muted: true
                                    elide: Text.ElideRight
                                    // Used of total, and what is left: "23 GB free"
                                    // alone does not say how big the disk is.
                                    text: root.driveSummary(modelData)
                                }
                            }
                        }

                        // How full it is, as one bar.
                        Rectangle {
                            width: parent.width
                            height: 6
                            radius: 3
                            color: Theme.surfaceContainerHighest
                            visible: modelData.total > 0
                            Rectangle {
                                width: modelData.total > 0
                                       ? parent.width * Math.min(1, (modelData.total - modelData.free) / modelData.total)
                                       : 0
                                height: parent.height
                                radius: parent.radius
                                color: Theme.primary
                            }
                        }
                    }

                    // Card puts everything inside an Item at z 1, so this has to
                    // sit above it or the label swallows the press.
                    // A TapHandler rather than a MouseArea: the sheet puts its
                    // content in a Flickable, and a MouseArea there never sees
                    // the press.
                    TapHandler {
                        onTapped: root.openPath(modelData.name)
                    }
                    HoverHandler { cursorShape: Qt.PointingHandCursor }
                }
            }
        }

        // ---- Folders and files inside ----
        Card {
            width: parent.width
            visible: root.path.length > 0
            Column {
                width: parent.width
                spacing: 0

                Repeater {
                    model: root.path.length > 0 ? root.entries : []
                    delegate: Item {
                        required property var modelData
                        required property int index
                        width: parent.width
                        height: 52

                        Rectangle {
                            anchors.fill: parent
                            color: hover.hovered ? Theme.surfaceContainerHigh : "transparent"
                            radius: Theme.radiusMd
                        }
                        HoverHandler { id: hover }

                        // The row stops short of the Download button rather
                        // than running underneath it: a Row lays its children
                        // out itself, so the button is not part of it.
                        Row {
                            anchors.left: parent.left
                            anchors.leftMargin: 8
                            anchors.right: downloadButton.visible ? downloadButton.left : parent.right
                            anchors.rightMargin: downloadButton.visible ? 12 : 0
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 12

                            Icon {
                                anchors.verticalCenter: parent.verticalCenter
                                name: modelData.isDir ? Icons.folder : Icons.file
                                size: 20
                                color: Theme.surfaceContent
                            }
                            Column {
                                // The name and its size take what the icon
                                // leaves: a fixed subtraction here is what put
                                // text under the Download button before.
                                width: parent.width - 20 - parent.spacing
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 1
                                Txt {
                                    width: parent.width
                                    role: "body"
                                    text: modelData.name
                                    elide: Text.ElideRight
                                }
                                Txt {
                                    width: parent.width
                                    role: "caption"
                                    muted: true
                                    elide: Text.ElideRight
                                    text: modelData.isDir ? qsTr("Folder")
                                                          : root.sizeText(modelData.size)
                                }
                            }
                        }

                        TapHandler {
                            enabled: modelData.isDir
                            onTapped: {
                                root.openPath(root.path.length === 0
                                              ? modelData.name
                                              : root.path + "/" + modelData.name)
                            }
                        }
                        HoverHandler {
                            cursorShape: modelData.isDir ? Qt.PointingHandCursor : Qt.ArrowCursor
                        }

                        // A file can be brought over; a folder cannot, yet.
                        Button {
                            id: downloadButton
                            anchors.right: parent.right
                            anchors.rightMargin: 8
                            anchors.verticalCenter: parent.verticalCenter
                            variant: "text"
                            size: "sm"
                            visible: !modelData.isDir
                            text: qsTr("Download")
                            onClicked: root.download(modelData.name)
                        }
                    }
                }

                Txt {
                    width: parent.width
                    visible: root.entries.length === 0 && !root.loading && root.error.length === 0
                    topPadding: 16
                    bottomPadding: 16
                    role: "bodySmall"
                    muted: true
                    horizontalAlignment: Text.AlignHCenter
                    text: qsTr("This folder is empty.")
                }
            }
        }

        Txt {
            width: parent.width
            visible: root.loading
            role: "bodySmall"
            muted: true
            text: qsTr("Reading…")
        }
    }

    /// A drive's capacity as one line: "36 GB used of 59 GB · 23 GB free".
    /// Nothing when the far PC did not measure it (a folder, or an older build).
    function driveSummary(entry) {
        if (entry.total === undefined || entry.total === null || entry.total <= 0)
            return ""
        const used = Math.max(0, entry.total - (entry.free || 0))
        return qsTr("%1 used of %2 · %3 free")
               .arg(root.sizeText(used))
               .arg(root.sizeText(entry.total))
               .arg(root.sizeText(entry.free || 0))
    }

    /// Bytes as a person reads them: "1.2 GB", "340 MB".
    function sizeText(bytes) {
        if (bytes < 0)
            return ""
        if (bytes < 1024)
            return bytes + " B"
        const units = ["KB", "MB", "GB", "TB"]
        let value = bytes / 1024
        let unit = 0
        while (value >= 1024 && unit < units.length - 1) {
            value /= 1024
            ++unit
        }
        return (value >= 10 ? Math.round(value) : value.toFixed(1)) + " " + units[unit]
    }
}