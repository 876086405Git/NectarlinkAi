// SPDX-License-Identifier: GPL-3.0-or-later
pragma Singleton
import QtQuick

// Stands in for the Rust Viewer in QML tests: whether a session is up, the
// PC it drives, and what the window asked of it.
QtObject {
    property bool active: false
    property string device: ""
    // The far PC's screens, as the bridge answers `displays()`.
    property string screens: "[]"
    property var started: []
    property int stopped: 0
    property var moves: []
    property var buttons: []
    property var keys: []
    property var texts: []
    property int displaysAsked: 0
    property var shownDisplays: []

    function reset() {
        active = false
        device = ""
        screens = "[]"
        started = []
        stopped = 0
        moves = []
        buttons = []
        keys = []
        texts = []
        displaysAsked = 0
        shownDisplays = []
    }

    function start(device) { started = started.concat([device]); active = true }
    function stop() { stopped += 1; active = false }
    function pointerMoved(dx, dy) { moves = moves.concat([{ dx: dx, dy: dy }]) }
    function button(name, action, x, y) {
        buttons = buttons.concat([{ name: name, action: action, x: x, y: y }])
    }
    function scrolled(dx, dy, x, y) {}
    function key(name, mods) { keys = keys.concat([name]) }
    function text(t) { texts = texts.concat([t]) }
    function displays() { return screens }
    function askDisplays() { displaysAsked += 1 }
    function showDisplay(id) { shownDisplays = shownDisplays.concat([id]) }
}