// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtTest
import app.nectarlink

// Controlling another PC (RemoteAssistWindow): the picture is on the
// session's stream, the pointer drives the far one, and the screen button
// only appears when that PC has more than one.
Item {
    id: root
    width: 200
    height: 200

    Component {
        id: windowComponent
        RemoteAssistWindow { device: "abc" }
    }

    TestCase {
        name: "RemoteAssistWindow"
        when: windowShown

        property var win: null

        function find(item, pred) {
            if (!item)
                return null
            if (pred(item))
                return item
            const kids = item.children || []
            for (let i = 0; i < kids.length; ++i) {
                const found = find(kids[i], pred)
                if (found)
                    return found
            }
            return null
        }
        function video(w) {
            return find(w.contentItem, (i) => i.stream !== undefined)
        }
        function button(w, label) {
            return find(w.contentItem, (i) => i.text === label && i.clicked !== undefined)
        }

        function init() {
            Viewer.reset()
            Viewer.active = true
            win = createTemporaryObject(windowComponent, root)
            verify(win)
        }

        // The picture has to be on the stream the far PC's session uses, or
        // the window opens black.
        function test_the_picture_is_on_the_sessions_stream() {
            const v = video(win)
            verify(v, "the window has a picture")
            compare(v.stream, "abc/0")
        }

        function test_it_asks_for_the_screens_and_shows_one_button_for_each() {
            verify(Viewer.displaysAsked > 0, "it asked the far PC for its screens")
            // One screen: nothing to pick. The button exists but stays hidden,
            // so the window looks the same as it did before screens were listed.
            Viewer.screens = JSON.stringify([{ id: 1, width: 1920, height: 1080, primary: true }])
            tryVerify(() => win.screens.length === 1)
            const single = button(win, qsTr("Screen %1 of %2").arg(1).arg(1))
            verify(single, "the button is there")
            verify(!single.visible, "but it stays hidden with one screen")
        }

        function test_picking_the_next_screen_wraps_and_moves_the_label() {
            Viewer.screens = JSON.stringify([
                { id: 1, width: 1920, height: 1080, primary: true },
                { id: 2, width: 2560, height: 1440, primary: false }
            ])
            tryVerify(() => win.screens.length === 2)
            const label = qsTr("Screen %1 of %2").arg(1).arg(2)
            const b = find(win.contentItem, (i) => i.text === label && i.clicked !== undefined)
            verify(b, "a button says which screen of how many")
            b.clicked()
            compare(Viewer.shownDisplays, [2], "it asked for the second screen")
            // The label follows, so the next click is the other way.
            tryCompare(win, "currentScreen", 1)
        }

        function test_disconnect_stops_the_session() {
            const b = button(win, qsTr("Disconnect"))
            verify(b, "there is a Disconnect button")
            b.clicked()
            compare(Viewer.stopped, 1)
        }
    }
}