// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtQuick.Window
import app.nectarlink

// Another PC's screen, with this PC's mouse and keyboard driving it.
//
// Input goes to `Viewer`: the pointer relatively (a remote desktop moves the
// far pointer by how far this one moved), a button where the picture was
// clicked, and keys with whatever modifiers are held.
Window {
    id: root

    /// The PC being controlled, from `Viewer`.
    required property string device

    /// The far PC's screens, as `Viewer` reports them.
    property var screens: []
    /// Which of them is showing, as an index into `screens`.
    property int currentScreen: 0

    // The list arrives from the far PC a moment after the session opens; the
    // picture is worth showing before it does, so this is not in the way.
    Timer {
        interval: 1500
        running: Viewer.active
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            const list = JSON.parse(Viewer.displays())
            if (list.length !== root.screens.length) {
                root.screens = list
                for (let i = 0; i < list.length; i++) {
                    if (list[i].primary) {
                        root.currentScreen = i
                        break
                    }
                }
            }
        }
    }

    Component.onCompleted: Viewer.askDisplays()

    title: qsTr("Controlling another PC")
    width: 1280
    height: 800
    color: "#000000"

    // A session can end from the far side; the window goes with it.
    Connections {
        target: Viewer
        function onActiveChanged() {
            if (!Viewer.active) {
                root.close()
            }
        }
    }

    onClosing: Viewer.stop()

    VideoView {
        id: video
        anchors.fill: parent
        /// `<device>/<session>`: the screen session, as a phone's mirror uses.
        stream: root.device + "/0"
    }

    // The pointer: relative movement, buttons where it was clicked, and the
    // wheel.
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        hoverEnabled: true
        cursorShape: Qt.BlankCursor
        preventStealing: true

        property real lastX: 0
        property real lastY: 0

        onPositionChanged: function (mouse) {
            Viewer.pointerMoved(mouse.x - lastX, mouse.y - lastY)
            lastX = mouse.x
            lastY = mouse.y
        }

        onPressed: function (mouse) {
            lastX = mouse.x
            lastY = mouse.y
            Viewer.button(buttonName(mouse.button), "down",
                          mouse.x / width, mouse.y / height)
        }

        onReleased: function (mouse) {
            Viewer.button(buttonName(mouse.button), "up",
                          mouse.x / width, mouse.y / height)
        }

        onWheel: function (wheel) {
            Viewer.scrolled(wheel.angleDelta.x / 120, wheel.angleDelta.y / 120,
                             wheel.x / width, wheel.y / height)
        }

        function buttonName(button) {
            if (button === Qt.RightButton) return "right"
            if (button === Qt.MiddleButton) return "middle"
            return "left"
        }
    }

    // Keys go to the far PC while this window has the focus.
    Keys.onPressed: function (event) {
        var name = keyName(event.key)
        if (name === "") {
            if (event.text !== "") {
                Viewer.text(event.text)
                event.accepted = true
            }
            return
        }
        Viewer.key(name, modifiers(event.modifiers))
        event.accepted = true
    }

    function modifiers(mods) {
        var held = []
        if (mods & Qt.ControlModifier) held.push("ctrl")
        if (mods & Qt.AltModifier) held.push("alt")
        if (mods & Qt.ShiftModifier) held.push("shift")
        if (mods & Qt.MetaModifier) held.push("win")
        return held.join(",")
    }

    /// The far PC's name for a key, or "" when it is plain text.
    function keyName(key) {
        var named = {
            [Qt.Key_Return]: "enter",
            [Qt.Key_Enter]: "enter",
            [Qt.Key_Backspace]: "backspace",
            [Qt.Key_Delete]: "delete",
            [Qt.Key_Left]: "left",
            [Qt.Key_Right]: "right",
            [Qt.Key_Up]: "up",
            [Qt.Key_Down]: "down",
            [Qt.Key_Tab]: "tab",
            [Qt.Key_Escape]: "escape",
            [Qt.Key_Home]: "home",
            [Qt.Key_End]: "end",
            [Qt.Key_PageUp]: "pageup",
            [Qt.Key_PageDown]: "pagedown",
            [Qt.Key_Space]: "space",
        }
        if (named[key] !== undefined) return named[key]
        if (key >= Qt.Key_A && key <= Qt.Key_Z) {
            return String.fromCharCode(key).toLowerCase()
        }
        if (key >= Qt.Key_0 && key <= Qt.Key_9) {
            return String.fromCharCode(key)
        }
        return ""
    }

    // Disconnect, out of the way until the pointer reaches the top edge.
    Rectangle {
        anchors { top: parent.top; horizontalCenter: parent.horizontalCenter }
        anchors.topMargin: 12
        width: disconnect.width + 24
        height: 40
        radius: 20
        color: "#CC000000"

        Row {
            anchors.centerIn: parent
            spacing: 8

            // Which of the far PC's screens: only when it has more than one,
            // and only once it has answered.
            Button {
                id: screens
                visible: root.screens.length > 1
                variant: "text"
                size: "sm"
                text: qsTr("Screen %1 of %2").arg(root.currentScreen + 1).arg(root.screens.length)
                onClicked: {
                    // Next screen, wrapping: one button is enough for the two
                    // or three a PC usually has.
                    const next = (root.currentScreen + 1) % root.screens.length
                    root.currentScreen = next
                    Viewer.showDisplay(root.screens[next].id)
                }
            }

            Button {
                id: disconnect
                variant: "tonal"
                size: "sm"
                text: qsTr("Disconnect")
                onClicked: Viewer.stop()
            }
        }
    }
}
