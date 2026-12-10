// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import app.nectarlink

// One thing this PC can do to another, as a chip inside a device card.
//
// A chip whose feature is not available is dimmed rather than hidden, and
// says why underneath: "the far PC has not allowed this" is a different
// problem from "this build cannot", and a greyed chip with no reason reads
// as a broken app.
Rectangle {
    id: chip

    property string title
    property string iconPath
    /// The feature state from `AppController.featureState`.
    property var feature: ({})
    /// What to say when it cannot be used, if anything.
    property string hint
    property bool active: false
    signal clicked

    readonly property bool available: feature.state === "available"
                     || feature.state === "partial"
    /// The reason to show, when the caller gave none.
    readonly property string reason: {
        if (chip.hint.length > 0)
            return chip.hint
        if (chip.available)
            return ""
        switch (feature.state) {
        case "locked":
            return qsTr("Not allowed yet")
        case "unsupported":
            return qsTr("Not supported")
        case "unknown":
            return qsTr("Waiting for the device")
        default:
            return ""
        }
    }

    width: row.implicitWidth + 28
    height: row.implicitHeight + 20
    radius: Theme.radiusMd
    color: {
        if (chip.active)
            return Theme.primaryContainer
        if (chip.available)
            return Theme.surfaceContainerHigh
        return "transparent"
    }
    border.width: chip.available || chip.active ? 0 : 1
    border.color: Theme.outlineVariant
    opacity: chip.available ? 1.0 : 0.6

    Accessible.role: Accessible.Button
    Accessible.name: chip.title
    Accessible.description: chip.reason
    Accessible.onPressAction: if (chip.available) chip.clicked()

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 8
        Icon {
            anchors.verticalCenter: parent.verticalCenter
            name: chip.iconPath
            size: 16
            color: chip.active ? Theme.primaryContainerContent : Theme.surfaceContent
        }
        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 1
            Txt {
                text: chip.title
                role: "label"
                color: chip.active ? Theme.primaryContainerContent : Theme.surfaceContent
            }
            Txt {
                visible: chip.reason.length > 0
                text: chip.reason
                role: "caption"
                muted: true
            }
        }
    }

    HoverHandler {
        cursorShape: chip.available ? Qt.PointingHandCursor : Qt.ArrowCursor
    }
    TapHandler {
        enabled: chip.available
        onTapped: chip.clicked()
    }
}