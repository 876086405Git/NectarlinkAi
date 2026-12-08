// SPDX-License-Identifier: GPL-3.0-or-later
// Generated from docs/design/icons.json by `cargo xtask icons`. Do not edit.
pragma Singleton
import QtQuick

// The app's icons. Glyphs are Material Symbols Rounded code points, each a
// one-character string, for Icon's `name`; the marks are filled outlines on
// a 24×24 grid for PathIcon.
QtObject {
    // The bundled icon font (assets/icons), renamed so an installed copy of
    // Material Symbols can't stand in for it.
    readonly property string fontFamily: "Material Symbols Rounded NL"
    // Glyphs that point one way: Icon flips them in right-to-left layouts.
    readonly property var mirrored: ({ "\ue0b2": true, "\ue0b4": true, "\ue0b5": true, "\ue14a": true, "\ue15a": true, "\ue163": true, "\ue166": true, "\ue241": true, "\ue5cb": true, "\ue5cc": true, "\ue89e": true })
    // The stroke drawings the glyphs had before Material Symbols, SVG paths on
    // a 24×24 grid (round caps and joins), by glyph: Icon draws these instead.
    // Glyphs added since have none and are drawn as glyphs.
    readonly property var strokes: ({
        "\ue02b": "M12 19v3M15 9.34V5a3 3 0 0 0-5.68-1.33M16.95 16.95A7 7 0 0 1 5 12v-2M18.89 13.23A7 7 0 0 0 19 12v-2M2 2l20 20M9 9v3a3 3 0 0 0 5.12 2.12", // micOff
        "\ue034": "M6 4h3a1 1 0 0 1 1 1v14a1 1 0 0 1-1 1H6a1 1 0 0 1-1-1V5a1 1 0 0 1 1-1zM15 4h3a1 1 0 0 1 1 1v14a1 1 0 0 1-1 1h-3a1 1 0 0 1-1-1V5a1 1 0 0 1 1-1z", // pause
        "\ue037": "M6 5a2 2 0 0 1 3.01-1.73l11 6.99a2 2 0 0 1 0 3.48l-11 7A2 2 0 0 1 6 19z", // play
        "\ue044": "M6.03 4.29A2 2 0 0 0 3 6v12a2 2 0 0 0 3.03 1.72l10-6a2 2 0 0 0 0-3.44zM20 5v14", // skipNext
        "\ue045": "M17.97 4.29A2 2 0 0 1 21 6v12a2 2 0 0 1-3.03 1.72l-10-6a2 2 0 0 1 0-3.44zM4 5v14", // skipPrevious
        "\ue047": "M7.5 6h9A1.5 1.5 0 0 1 18 7.5v9a1.5 1.5 0 0 1-1.5 1.5h-9A1.5 1.5 0 0 1 6 16.5v-9A1.5 1.5 0 0 1 7.5 6z", // stopSquare
        "\ue04b": "M4 6h10a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2zM16 10.5l5.25-3.06a.5.5 0 0 1 .75.43v8.26a.5.5 0 0 1-.75.43L16 13.5", // video
        "\ue04d": "M11 4.7a.7.7 0 0 0-1.2-.5L6.4 7.6A1.4 1.4 0 0 1 5.4 8H3a1 1 0 0 0-1 1v6a1 1 0 0 0 1 1h2.4a1.4 1.4 0 0 1 1 .4l3.4 3.4a.7.7 0 0 0 1.2-.5zM16 9a5 5 0 0 1 0 6", // volumeDown
        "\ue04f": "M11 4.7a.7.7 0 0 0-1.2-.5L6.4 7.6A1.4 1.4 0 0 1 5.4 8H3a1 1 0 0 0-1 1v6a1 1 0 0 0 1 1h2.4a1.4 1.4 0 0 1 1 .4l3.4 3.4a.7.7 0 0 0 1.2-.5zM16.5 9.5l5 5M21.5 9.5l-5 5", // soundOff
        "\ue050": "M11 4.7a.7.7 0 0 0-1.2-.5L6.4 7.6A1.4 1.4 0 0 1 5.4 8H3a1 1 0 0 0-1 1v6a1 1 0 0 0 1 1h2.4a1.4 1.4 0 0 1 1 .4l3.4 3.4a.7.7 0 0 0 1.2-.5zM16 9a5 5 0 0 1 0 6M19.36 18.36a9 9 0 0 0 0-12.72", // speaker, volumeUp
        "\ue056": "M21 12a9 9 0 1 1-9-9 9.75 9.75 0 0 1 6.74 2.74L21 8M21 3v5h-5", // forward10
        "\ue059": "M3 12a9 9 0 1 0 9-9 9.75 9.75 0 0 0-6.74 2.74L3 8M3 3v5h5", // rewind10
        "\ue061": "M12 6a6 6 0 1 0 0 12 6 6 0 0 0 0-12z", // record
        "\ue069": "M4 4h16a2 2 0 0 1 2 2v12a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2zM2 8h20M6 4v4M10 4v4", // window
        "\ue0b2": "M7 17L17 7M9 7h8v8", // callOutgoing
        "\ue0b4": "M3 8l6 6 5-5 7 7M3 14V8h6", // callMissed
        "\ue0b5": "M17 7L7 17M7 9v8h8", // callIncoming
        "\ue0bc": "M5.2 4.5a.8.8 0 1 0 1.6 0 .8.8 0 1 0-1.6 0M11.2 4.5a.8.8 0 1 0 1.6 0 .8.8 0 1 0-1.6 0M17.2 4.5a.8.8 0 1 0 1.6 0 .8.8 0 1 0-1.6 0M5.2 10a.8.8 0 1 0 1.6 0 .8.8 0 1 0-1.6 0M11.2 10a.8.8 0 1 0 1.6 0 .8.8 0 1 0-1.6 0M17.2 10a.8.8 0 1 0 1.6 0 .8.8 0 1 0-1.6 0M5.2 15.5a.8.8 0 1 0 1.6 0 .8.8 0 1 0-1.6 0M11.2 15.5a.8.8 0 1 0 1.6 0 .8.8 0 1 0-1.6 0M17.2 15.5a.8.8 0 1 0 1.6 0 .8.8 0 1 0-1.6 0M11.2 20.5a.8.8 0 1 0 1.6 0 .8.8 0 1 0-1.6 0", // dialpad
        "\ue0c9": "M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2zM8 8.5h8M8 12.5h5", // messages
        "\ue145": "M12 5v14M5 12h14", // plus
        "\ue14a": "M10 5a2 2 0 0 0-1.34.52l-6.33 5.74a1 1 0 0 0 0 1.48l6.33 5.74A2 2 0 0 0 10 19h10a2 2 0 0 0 2-2V7a2 2 0 0 0-2-2zM12 9l6 6M18 9l-6 6", // backspace
        "\ue14d": "M10 8h10a2 2 0 0 1 2 2v10a2 2 0 0 1-2 2H10a2 2 0 0 1-2-2V10a2 2 0 0 1 2-2zM4 16a2 2 0 0 1-2-2V4a2 2 0 0 1 2-2h10a2 2 0 0 1 2 2", // copy
        "\ue14f": "M9 2h6a1 1 0 0 1 1 1v2a1 1 0 0 1-1 1H9a1 1 0 0 1-1-1V3a1 1 0 0 1 1-1zM16 4h2a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2h2", // clipboard
        "\ue159": "M4 4h16a2 2 0 0 1 2 2v12a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2zM22 6l-10 7L2 6", // mail
        "\ue163": "M14.54 21.69a.5.5 0 0 0 .94-.02l6.5-19a.5.5 0 0 0-.64-.64l-19 6.5a.5.5 0 0 0-.02.94l7.93 3.18a2 2 0 0 1 1.11 1.11zM21.85 2.15L10.91 13.09", // send
        "\ue16f": "M18.84 12.25l1.72-1.71a5 5 0 0 0-7.07-7.07l-1.72 1.71M5.17 11.75l-1.71 1.71a5 5 0 0 0 7.07 7.07l1.71-1.71M8 2v3M2 8h3M16 19v3M19 16h3", // unlink
        "\ue1a5": "M4 6h12a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2zM21.5 10v4", // battery
        "\ue1a7": "M7 7l10 10-5 5V2l5 5L7 17", // bluetooth
        "\ue1e0": "M10 3v4M14 3v4M7 7h10v5a2 2 0 0 1-2 2H9a2 2 0 0 1-2-2zM12 14v7", // usb
        "\ue201": "M7.5 2h9A2.5 2.5 0 0 1 19 4.5V13M19 17v2.5a2.5 2.5 0 0 1-2.5 2.5h-9A2.5 2.5 0 0 1 5 19.5V5M10 18.5h4M2 2l20 20", // screenOff
        "\ue202": "M4.5 19v-2M9.5 19v-6M14.5 19v-10M19.5 19V5", // signal
        "\ue226": "M16 6l-8.41 8.59a2 2 0 0 0 2.83 2.83l8.41-8.59a4 4 0 1 0-5.66-5.66l-8.38 8.55a6 6 0 1 0 8.49 8.49l8.38-8.55", // attach
        "\ue241": "M9 6h11M9 12h11M9 18h11M4.5 6h.01M4.5 12h.01M4.5 18h.01", // listBullets
        "\ue262": "M4 7V4h16v3M12 4v16M9 20h6", // text
        "\ue2c7": "M20 20a2 2 0 0 0 2-2V8a2 2 0 0 0-2-2h-7.9a2 2 0 0 1-1.69-.9L9.6 3.9A2 2 0 0 0 7.93 3H4a2 2 0 0 0-2 2v13a2 2 0 0 0 2 2z", // folder
        "\ue30c": "M4 3h16a2 2 0 0 1 2 2v10a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2zM8 21h8M12 17v4", // desktop
        "\ue312": "M4 5h16a2 2 0 0 1 2 2v10a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V7a2 2 0 0 1 2-2zM6 9.5h1.5M10 9.5h1.5M14 9.5h1.5M17.5 9.5H19M7 14h10", // keyboard
        "\ue31d": "M12 2a3 3 0 0 1 3 3v7a3 3 0 0 1-6 0V5a3 3 0 0 1 3-3zM19 10v2a7 7 0 0 1-14 0v-2M12 19v3", // mic
        "\ue321": "M6 5h12a2 2 0 0 1 2 2v8.5a2 2 0 0 0 .21.9l1.07 2.15a1 1 0 0 1-.9 1.45H3.62a1 1 0 0 1-.9-1.45L3.79 16.4A2 2 0 0 0 4 15.5V7a2 2 0 0 1 2-2zM3.95 16h16.1", // laptop
        "\ue3a5": "M8 3h11a2 2 0 0 1 2 2v11a2 2 0 0 1-2 2H8a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2zM4 7v11a3 3 0 0 0 3 3h11", // glass
        "\ue3ab": "M12 8a4 4 0 1 0 0 8 4 4 0 0 0 0-8zM12 2v2M12 20v2M4.93 4.93l1.41 1.41M17.66 17.66l1.41 1.41M2 12h2M20 12h2M6.34 17.66l-1.41 1.41M19.07 4.93l-1.41 1.41", // brightness
        "\ue3f4": "M4 5a2 2 0 0 1 2-2h12a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2zM8.5 10a1.5 1.5 0 1 0 0-3 1.5 1.5 0 0 0 0 3zM4 17l4.5-4.5a1.5 1.5 0 0 1 2.12 0L14 16l2.5-2.5a1.5 1.5 0 0 1 2.12 0L20 15", // photo
        "\ue405": "M9 18V5l12-2v13M9 18a3 3 0 1 1-6 0 3 3 0 0 1 6 0zM21 16a3 3 0 1 1-6 0 3 3 0 0 1 6 0z", // music
        "\ue40a": "M12 22a1 1 0 0 1 0-20 10 9 0 0 1 10 9 5 5 0 0 1-5 5h-2.25a1.75 1.75 0 0 0-1.4 2.8l.3.4a1.75 1.75 0 0 1-1.4 2.8zM13 6.5a.6.6 0 1 0 1.2 0 .6.6 0 1 0-1.2 0M17 10.5a.6.6 0 1 0 1.2 0 .6.6 0 1 0-1.2 0M6 12.5a.6.6 0 1 0 1.2 0 .6.6 0 1 0-1.2 0M8 7.5a.6.6 0 1 0 1.2 0 .6.6 0 1 0-1.2 0", // palette
        "\ue412": "M14 4a2 2 0 0 1 1.76 1.05l.49.9A2 2 0 0 0 18 7h2a2 2 0 0 1 2 2v9a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V9a2 2 0 0 1 2-2h2a2 2 0 0 0 1.76-1.05l.49-.9A2 2 0 0 1 10 4zM12 10a3 3 0 1 0 0 6 3 3 0 0 0 0-6z", // camera
        "\ue51c": "M20.99 12.49a9 9 0 1 1-9.47-9.47c.4-.02.62.46.4.8a6 6 0 0 0 8.27 8.27c.34-.22.82 0 .8.4z", // moon
        "\ue5c3": "M4.5 3h4A1.5 1.5 0 0 1 10 4.5v4A1.5 1.5 0 0 1 8.5 10h-4A1.5 1.5 0 0 1 3 8.5v-4A1.5 1.5 0 0 1 4.5 3zM15.5 3h4A1.5 1.5 0 0 1 21 4.5v4a1.5 1.5 0 0 1-1.5 1.5h-4A1.5 1.5 0 0 1 14 8.5v-4A1.5 1.5 0 0 1 15.5 3zM4.5 14h4a1.5 1.5 0 0 1 1.5 1.5v4A1.5 1.5 0 0 1 8.5 21h-4A1.5 1.5 0 0 1 3 19.5v-4A1.5 1.5 0 0 1 4.5 14zM15.5 14h4a1.5 1.5 0 0 1 1.5 1.5v4a1.5 1.5 0 0 1-1.5 1.5h-4a1.5 1.5 0 0 1-1.5-1.5v-4a1.5 1.5 0 0 1 1.5-1.5z", // apps
        "\ue5cb": "M15 18l-6-6 6-6", // back
        "\ue5cc": "M9 18l6-6-6-6", // chevronRight
        "\ue5cd": "M18 6L6 18M6 6l12 12", // close
        "\ue5ce": "M18 15l-6-6-6 6", // chevronUp
        "\ue5cf": "M6 9l6 6 6-6", // chevronDown
        "\ue5d3": "M5 12a1 1 0 1 0 2 0 1 1 0 1 0-2 0M11 12a1 1 0 1 0 2 0 1 1 0 1 0-2 0M17 12a1 1 0 1 0 2 0 1 1 0 1 0-2 0", // more
        "\ue5d5": "M3 12a9 9 0 0 1 15-6.7L21 8M21 3v5h-5M21 12a9 9 0 0 1-15 6.7L3 16M3 21v-5h5", // refresh
        "\ue63e": "M2 8.82a15 15 0 0 1 20 0M5 12.86a10 10 0 0 1 14 0M8.5 16.43a5 5 0 0 1 7 0M11.5 19.8a.5.5 0 1 0 1 0 .5.5 0 1 0-1 0", // wifi
        "\ue65f": "M4 14a1 1 0 0 1-.78-1.63l9.9-10.2a.5.5 0 0 1 .86.46l-1.92 6.02A1 1 0 0 0 13 10h7a1 1 0 0 1 .78 1.63l-9.9 10.2a.5.5 0 0 1-.86-.46l1.92-6.02A1 1 0 0 0 11 14z", // sparkle
        "\ue668": "M20 6L9 17l-5-5", // check
        "\ue798": "M12 3a5.5 5.5 0 1 0 0 11 5.5 5.5 0 0 0 0-11zM8.5 9a5.5 5.5 0 1 0 0 11 5.5 5.5 0 0 0 0-11zM15.5 9a5.5 5.5 0 1 0 0 11 5.5 5.5 0 0 0 0-11z", // colorDrop
        "\ue7ba": "M7.5 2h9A2.5 2.5 0 0 1 19 4.5v15a2.5 2.5 0 0 1-2.5 2.5h-9A2.5 2.5 0 0 1 5 19.5v-15A2.5 2.5 0 0 1 7.5 2zM10 18.5h4", // phone
        "\ue7f5": "M10.27 21a2 2 0 0 0 3.46 0M3.26 15.33A1 1 0 0 0 4 17h16a1 1 0 0 0 .74-1.67C19.41 13.96 18 12.5 18 8A6 6 0 0 0 6 8c0 4.5-1.41 5.96-2.74 7.33z", // bell
        "\ue7f7": "M10.27 21a2 2 0 0 0 3.46 0M3.26 15.33A1 1 0 0 0 4 17h16a1 1 0 0 0 .74-1.67C19.41 13.96 18 12.5 18 8A6 6 0 0 0 6 8c0 4.5-1.41 5.96-2.74 7.33zM4 2C2.8 3.7 2 5.7 2 8M20 2c1.2 1.7 2 3.7 2 6", // ring
        "\ue80d": "M18 8a3 3 0 1 0 0-6 3 3 0 0 0 0 6zM6 15a3 3 0 1 0 0-6 3 3 0 0 0 0 6zM18 22a3 3 0 1 0 0-6 3 3 0 0 0 0 6zM8.59 13.51l6.83 3.98M15.41 6.51l-6.82 3.98", // share
        "\ue85d": "M9 2h6a1 1 0 0 1 1 1v2a1 1 0 0 1-1 1H9a1 1 0 0 1-1-1V3a1 1 0 0 1 1-1zM16 4h2a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2h2M8.5 11h7M8.5 14.5h7M8.5 18h4.5", // clipboardList
        "\ue86f": "M16 18l6-6-6-6M8 6l-6 6 6 6", // code
        "\ue871": "M5 3h4a2 2 0 0 1 2 2v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2zM15 3h4a2 2 0 0 1 2 2v2a2 2 0 0 1-2 2h-4a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2zM15 11h4a2 2 0 0 1 2 2v6a2 2 0 0 1-2 2h-4a2 2 0 0 1-2-2v-6a2 2 0 0 1 2-2zM5 15h4a2 2 0 0 1 2 2v2a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-2a2 2 0 0 1 2-2z", // deck
        "\ue873": "M15 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V7zM14 2v4a2 2 0 0 0 2 2h4", // file
        "\ue87a": "M12 2a10 10 0 1 0 0 20 10 10 0 0 0 0-20zM16.24 7.76l-2.12 6.36-6.36 2.12 2.12-6.36 6.36-2.12z", // compass
        "\ue87e": "M19 14c1.49-1.46 3-3.21 3-5.5A5.5 5.5 0 0 0 16.5 3c-1.76 0-3 .5-4.5 2-1.5-1.5-2.74-2-4.5-2A5.5 5.5 0 0 0 2 8.5c0 2.3 1.5 4.05 3 5.5l7 7z", // heart
        "\ue88e": "M12 2a10 10 0 1 0 0 20 10 10 0 0 0 0-20zM12 16v-4M11.6 8a.4.4 0 1 0 .8 0 .4.4 0 1 0-.8 0", // info
        "\ue899": "M5 11h14a2 2 0 0 1 2 2v7a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-7a2 2 0 0 1 2-2zM7 11V7a5 5 0 0 1 10 0v4M12 15.5v2", // lock
        "\ue89e": "M15 3h6v6M10 14L21 3M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6", // openExternal
        "\ue8b3": "M4 12a8 8 0 1 0 8-8 8.7 8.7 0 0 0-6 2.4L4 8.5M4 4v4.5h4.5M12 7.5v4.5l3.2 1.8", // history
        "\ue8b8": "M12 9a3 3 0 1 0 0 6 3 3 0 0 0 0-6zM9.67 4.14a2.34 2.34 0 0 1 4.66 0 2.34 2.34 0 0 0 3.32 1.91 2.34 2.34 0 0 1 2.33 4.03 2.34 2.34 0 0 0 0 3.84 2.34 2.34 0 0 1-2.33 4.03 2.34 2.34 0 0 0-3.32 1.91 2.34 2.34 0 0 1-4.66 0 2.34 2.34 0 0 0-3.32-1.91 2.34 2.34 0 0 1-2.33-4.03 2.34 2.34 0 0 0 0-3.84 2.34 2.34 0 0 1 2.33-4.03 2.34 2.34 0 0 0 3.32-1.91z", // settings
        "\ue8f5": "M10.73 5.08a10.74 10.74 0 0 1 11.2 6.57 1 1 0 0 1 0 .7 10.75 10.75 0 0 1-1.44 2.49M14.08 14.16a3 3 0 0 1-4.24-4.24M17.48 17.5a10.75 10.75 0 0 1-15.42-5.15 1 1 0 0 1 0-.7 10.75 10.75 0 0 1 4.45-5.14M2 2l20 20", // eyeOff
        "\ue92e": "M3 6h18M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6M8 6V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2M10 11v6M14 11v6", // trash
        "\ue945": "M8 5a1 1 0 1 0 2 0 1 1 0 1 0-2 0M8 12a1 1 0 1 0 2 0 1 1 0 1 0-2 0M8 19a1 1 0 1 0 2 0 1 1 0 1 0-2 0M14 5a1 1 0 1 0 2 0 1 1 0 1 0-2 0M14 12a1 1 0 1 0 2 0 1 1 0 1 0-2 0M14 19a1 1 0 1 0 2 0 1 1 0 1 0-2 0", // grip
        "\ue997": "M12 3a5.5 5.5 0 1 0 0 11 5.5 5.5 0 0 0 0-11zM8.5 9a5.5 5.5 0 1 0 0 11 5.5 5.5 0 0 0 0-11zM15.5 9a5.5 5.5 0 1 0 0 11 5.5 5.5 0 0 0 0-11z", // colorSwatch
        "\ue9b2": "M3 10a2 2 0 0 1 .71-1.53l7-6a2 2 0 0 1 2.58 0l7 6A2 2 0 0 1 21 10v9a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2zM9 21v-6a2 2 0 0 1 2-2h2a2 2 0 0 1 2 2v6", // home
        "\ue9de": "M9 11l3 3L22 4M21 12v7a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h11", // checkSquare
        "\ue9e0": "M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10zM9 12l2 2 4-4", // shield
        "\ue9f5": "M7 7h10a5 5 0 0 1 0 10H7A5 5 0 0 1 7 7zM10 12a3 3 0 1 1-6 0 3 3 0 0 1 6 0z", // toggleOff
        "\ue9f6": "M7 7h10a5 5 0 0 1 0 10H7A5 5 0 0 1 7 7zM20 12a3 3 0 1 1-6 0 3 3 0 0 1 6 0z", // toggleOn
        "\uea07": "M12 2a10 10 0 1 0 0 20 10 10 0 0 0 0-20zM2 12h20M12 2a14.5 14.5 0 0 0 0 20 14.5 14.5 0 0 0 0-20", // globe
        "\uea0b": "M4 14a1 1 0 0 1-.78-1.63l9.9-10.2a.5.5 0 0 1 .86.46l-1.92 6.02A1 1 0 0 0 13 10h7a1 1 0 0 1 .78 1.63l-9.9 10.2a.5.5 0 0 1-.86-.46l1.92-6.02A1 1 0 0 0 11 14z", // bolt
        "\uea19": "M4 19.5A2.5 2.5 0 0 1 6.5 17H20M4 19.5A2.5 2.5 0 0 0 6.5 22H20V2H6.5A2.5 2.5 0 0 0 4 4.5v15zM8 7h8M8 11h6", // book
        "\ueb8e": "M4 17l6-6-6-6M12 19h8", // terminal
        "\uef49": "M3 10.2v3.6a1.2 1.2 0 0 0 1.2 1.2H7l8.6 4.6a.6.6 0 0 0 .9-.5V4.9a.6.6 0 0 0-.9-.5L7 9H4.2A1.2 1.2 0 0 0 3 10.2zM7 15l1.6 4.6M20 9.5a3.5 3.5 0 0 1 0 5", // megaphone, whatsNew
        "\uef6b": "M4 3h3a1 1 0 0 1 1 1v3a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1V4a1 1 0 0 1 1-1zM17 3h3a1 1 0 0 1 1 1v3a1 1 0 0 1-1 1h-3a1 1 0 0 1-1-1V4a1 1 0 0 1 1-1zM4 16h3a1 1 0 0 1 1 1v3a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1v-3a1 1 0 0 1 1-1zM16 16h4v4h-4zM12 4v4M4 12h4M12 12h4M12 16v4M20 12h-1", // qr
        "\uef7a": "M11 3a8 8 0 1 0 0 16 8 8 0 0 0 0-16zM21 21l-4.34-4.34", // search
        "\uefef": "M10 2v2M14 2v2M6 2v2M16 8a1 1 0 0 1 1 1v8a4 4 0 0 1-4 4H7a4 4 0 0 1-4-4V9a1 1 0 0 1 1-1h14a4 4 0 1 1 0 8h-1", // coffee
        "\uf00b": "M17 2a1 1 0 0 1 1 1v4a3 3 0 0 1-.6 1.8l-.6.8A4 4 0 0 0 16 12v8a2 2 0 0 1-2 2h-4a2 2 0 0 1-2-2v-8a4 4 0 0 0-.8-2.4l-.6-.8A3 3 0 0 1 6 7V3a1 1 0 0 1 1-1zM6 6h12M12 13v1", // flashlight
        "\uf083": "M21.73 18l-8-14a2 2 0 0 0-3.48 0l-8 14A2 2 0 0 0 4 21h16a2 2 0 0 0 1.73-3zM12 9v4M11.6 17a.4.4 0 1 0 .8 0 .4.4 0 1 0-.8 0", // warning
        "\uf090": "M12 15V3M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4M7 10l5 5 5-5", // download
        "\uf097": "M21.17 6.81a1 1 0 0 0-3.98-3.98L3.84 16.17a2 2 0 0 0-.5.83l-1.32 4.35a.5.5 0 0 0 .62.62l4.35-1.32a2 2 0 0 0 .83-.5zM15 5l4 4", // edit
        "\uf09a": "M11.53 2.3a.53.53 0 0 1 .95 0l2.31 4.68a2.12 2.12 0 0 0 1.6 1.16l5.16.75a.53.53 0 0 1 .3.9l-3.74 3.64a2.12 2.12 0 0 0-.61 1.88l.88 5.14a.53.53 0 0 1-.77.56l-4.62-2.43a2.12 2.12 0 0 0-1.97 0l-4.62 2.43a.53.53 0 0 1-.77-.56l.88-5.14a2.12 2.12 0 0 0-.61-1.88L2.16 9.8a.53.53 0 0 1 .3-.9l5.16-.76a2.12 2.12 0 0 0 1.6-1.16z", // star
        "\uf0bc": "M10.68 13.31a16 16 0 0 0 3.41 2.6l1.27-1.27a2 2 0 0 1 2.11-.45 12.84 12.84 0 0 0 2.81.7 2 2 0 0 1 1.72 2v3a2 2 0 0 1-2.18 2 19.79 19.79 0 0 1-8.63-3.07 19.42 19.42 0 0 1-3.33-2.67m-2.67-3.34a19.79 19.79 0 0 1-3.07-8.63A2 2 0 0 1 4.11 2h3a2 2 0 0 1 2 1.72 12.84 12.84 0 0 0 .7 2.81 2 2 0 0 1-.45 2.11L8.09 9.91M22 2L2 22", // callEnd
        "\uf0d3": "M12 11a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM19 21v-2a4 4 0 0 0-4-4H9a4 4 0 0 0-4 4v2", // person
        "\uf0d4": "M13.83 16.57a1 1 0 0 0 1.21-.3l.36-.47A2 2 0 0 1 17 15h3a2 2 0 0 1 2 2v3a2 2 0 0 1-2 2A18 18 0 0 1 2 4a2 2 0 0 1 2-2h3a2 2 0 0 1 2 2v3a2 2 0 0 1-.8 1.6l-.47.35a1 1 0 0 0-.29 1.23 14 14 0 0 0 6.39 6.39z", // call
        "\uf10d": "M12 17v5M9 10.76a2 2 0 0 1-1.11 1.79l-1.78.9A2 2 0 0 0 5 15.24V16a1 1 0 0 0 1 1h12a1 1 0 0 0 1-1v-.76a2 2 0 0 0-1.11-1.79l-1.78-.9A2 2 0 0 1 15 10.76V7a1 1 0 0 1 1-1 2 2 0 0 0 0-4H8a2 2 0 0 0 0 4 1 1 0 0 1 1 1z", // pin
        "\uf1ce": "M15 3h6v6M9 21H3v-6M21 3l-7 7M3 21l7-7", // resize
        "\uf1db": "M20 10c0 4.99-5.54 10.19-7.4 11.8a1 1 0 0 1-1.2 0C9.54 20.19 4 14.99 4 10a8 8 0 0 1 16 0M12 7a3 3 0 1 0 0 6 3 3 0 0 0 0-6z", // location
        "\uf206": "M4 8V6a2 2 0 0 1 2-2h2M16 4h2a2 2 0 0 1 2 2v2M20 16v2a2 2 0 0 1-2 2h-2M8 20H6a2 2 0 0 1-2-2v-2M7 8h10v8H7zM9.5 11h5M9.5 13.5h3.5", // scan
        "\uf2d5": "M8 3h7a2 2 0 0 1 2 2v6M16 21H9a2 2 0 0 1-2-2v-6M3 8l4-4 4 4M7 4v6a2 2 0 0 0 2 2M21 16l-4 4-4-4M17 20v-6a2 2 0 0 0-2-2", // rotate
        "\uf2df": "M12 17H4a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h13a2 2 0 0 1 2 2v2M6 21h6M9 17v4M16.5 9h3.5a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2h-3.5a2 2 0 0 1-2-2v-8a2 2 0 0 1 2-2zM17.5 18h1.5", // mirror
        "\uf500": "M12 3L2 8l10 5 10-5-10-5zM2 13l10 5 10-5M2 18l10 5 10-5", // shelf
        "\uf64d": "M15 3h6v6M10 14L21 3M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6", // popOut
        "\uf732": "M4 4h16a2 2 0 0 1 2 2v12a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2zM9 7.5h6", // island
        "\uf8c7": "M12 2v10M18.4 6.6a9 9 0 1 1-12.77.04", // power
    })

    readonly property string apps: "\ue5c3" // apps
    readonly property string arrowDown: "\ue5db" // arrow_downward
    readonly property string arrowUp: "\ue5d8" // arrow_upward
    readonly property string attach: "\ue226" // attach_file
    readonly property string back: "\ue5cb" // chevron_left
    readonly property string backspace: "\ue14a" // backspace
    readonly property string battery: "\ue1a5" // battery_full
    readonly property string bell: "\ue7f5" // notifications
    readonly property string bluetooth: "\ue1a7" // bluetooth
    readonly property string bolt: "\uea0b" // bolt
    readonly property string book: "\uea19" // menu_book
    readonly property string brightness: "\ue3ab" // brightness_6
    readonly property string call: "\uf0d4" // call
    readonly property string callEnd: "\uf0bc" // call_end
    readonly property string callIncoming: "\ue0b5" // call_received
    readonly property string callMissed: "\ue0b4" // call_missed
    readonly property string callOutgoing: "\ue0b2" // call_made
    readonly property string camera: "\ue412" // photo_camera
    readonly property string check: "\ue668" // check
    readonly property string checkSquare: "\ue9de" // check_box
    readonly property string chevronDown: "\ue5cf" // expand_more
    readonly property string chevronRight: "\ue5cc" // chevron_right
    readonly property string chevronUp: "\ue5ce" // expand_less
    readonly property string clipboard: "\ue14f" // content_paste
    readonly property string clipboardList: "\ue85d" // assignment
    readonly property string close: "\ue5cd" // close
    readonly property string code: "\ue86f" // code
    readonly property string coffee: "\uefef" // coffee
    readonly property string colorDrop: "\ue798" // water_drop
    readonly property string colorSwatch: "\ue997" // colors
    readonly property string columns: "\uf847" // view_column_2
    readonly property string compass: "\ue87a" // explore
    readonly property string copy: "\ue14d" // content_copy
    readonly property string deck: "\ue871" // dashboard
    readonly property string desktop: "\ue30c" // desktop_windows
    readonly property string dialpad: "\ue0bc" // dialpad
    readonly property string download: "\uf090" // download
    readonly property string edit: "\uf097" // edit
    readonly property string eyeOff: "\ue8f5" // visibility_off
    readonly property string file: "\ue873" // description
    readonly property string flashlight: "\uf00b" // flashlight_on
    readonly property string folder: "\ue2c7" // folder
    readonly property string forward10: "\ue056" // forward_10
    readonly property string gamepad: "\uea28" // sports_esports
    readonly property string glass: "\ue3a5" // blur_on
    readonly property string globe: "\uea07" // language
    readonly property string grip: "\ue945" // drag_indicator
    readonly property string heart: "\ue87e" // favorite
    readonly property string history: "\ue8b3" // history
    readonly property string home: "\ue9b2" // home
    readonly property string info: "\ue88e" // info
    readonly property string island: "\uf732" // top_panel_open
    readonly property string keyboard: "\ue312" // keyboard
    readonly property string laptop: "\ue321" // laptop_windows
    readonly property string listBullets: "\ue241" // format_list_bulleted
    readonly property string location: "\uf1db" // location_on
    readonly property string lock: "\ue899" // lock
    readonly property string mail: "\ue159" // mail
    readonly property string megaphone: "\uef49" // campaign
    readonly property string messages: "\ue0c9" // chat
    readonly property string mic: "\ue31d" // mic
    readonly property string micOff: "\ue02b" // mic_off
    readonly property string minimize: "\ue931" // minimize
    readonly property string mirror: "\uf2df" // mobile_screen_share
    readonly property string moon: "\ue51c" // dark_mode
    readonly property string more: "\ue5d3" // more_horiz
    readonly property string music: "\ue405" // music_note
    readonly property string openExternal: "\ue89e" // open_in_new
    readonly property string palette: "\ue40a" // palette
    readonly property string pause: "\ue034" // pause
    readonly property string person: "\uf0d3" // person
    readonly property string phone: "\ue7ba" // smartphone
    readonly property string photo: "\ue3f4" // image
    readonly property string pin: "\uf10d" // push_pin
    readonly property string play: "\ue037" // play_arrow
    readonly property string plus: "\ue145" // add
    readonly property string popOut: "\uf64d" // pip
    readonly property string power: "\uf8c7" // power_settings_new
    readonly property string qr: "\uef6b" // qr_code
    readonly property string record: "\ue061" // fiber_manual_record
    readonly property string redo: "\ue15a" // redo
    readonly property string refresh: "\ue5d5" // refresh
    readonly property string resize: "\uf1ce" // open_in_full
    readonly property string rewind10: "\ue059" // replay_10
    readonly property string ring: "\ue7f7" // notifications_active
    readonly property string rotate: "\uf2d5" // screen_rotation
    readonly property string scan: "\uf206" // qr_code_scanner
    readonly property string screenOff: "\ue201" // mobile_off
    readonly property string search: "\uef7a" // search
    readonly property string send: "\ue163" // send
    readonly property string settings: "\ue8b8" // settings
    readonly property string share: "\ue80d" // share
    readonly property string shelf: "\uf500" // stacks
    readonly property string shield: "\ue9e0" // shield
    readonly property string signal: "\ue202" // signal_cellular_alt
    readonly property string skipNext: "\ue044" // skip_next
    readonly property string skipPrevious: "\ue045" // skip_previous
    readonly property string soundOff: "\ue04f" // volume_off
    readonly property string sparkle: "\ue65f" // auto_awesome
    readonly property string speaker: "\ue050" // volume_up
    readonly property string star: "\uf09a" // star
    readonly property string stopSquare: "\ue047" // stop
    readonly property string switchCamera: "\uefeb" // cameraswitch
    readonly property string terminal: "\ueb8e" // terminal
    readonly property string text: "\ue262" // text_fields
    readonly property string toggleOff: "\ue9f5" // toggle_off
    readonly property string toggleOn: "\ue9f6" // toggle_on
    readonly property string trash: "\ue92e" // delete
    readonly property string turnRight: "\ueaab" // rotate_90_degrees_cw
    readonly property string undo: "\ue166" // undo
    readonly property string unlink: "\ue16f" // link_off
    readonly property string usb: "\ue1e0" // usb
    readonly property string video: "\ue04b" // videocam
    readonly property string volumeDown: "\ue04d" // volume_down
    readonly property string volumeUp: "\ue050" // volume_up
    readonly property string warning: "\uf083" // warning
    readonly property string whatsNew: "\uef49" // campaign
    readonly property string wide: "\uf730" // width
    readonly property string wifi: "\ue63e" // wifi
    readonly property string window: "\ue069" // web_asset

    // The Weavela mark in one colour (desktop/app/src/mark.rs). PathIcon
    // draws `markLarge` from 32 device pixels up: a gap sets the drop apart
    // from the loops where there are enough pixels for it.
    readonly property string mark: "M11.75 12L11.74 12.25L11.72 12.5L11.67 12.75L11.62 13L11.54 13.24L11.45 13.47L11.35 13.7L11.23 13.93L11.1 14.14L10.95 14.34L10.79 14.54L10.62 14.72L10.44 14.9L10.24 15.06L10.04 15.2L9.82 15.34L9.6 15.45L9.37 15.56L9.13 15.65L8.89 15.72L8.65 15.78L8.4 15.82L8.15 15.84L7.9 15.85L7.64 15.84L7.39 15.82L7.14 15.78L6.9 15.72L6.66 15.65L6.42 15.56L6.19 15.45L5.97 15.34L5.76 15.2L5.55 15.06L5.36 14.9L5.17 14.72L5 14.54L4.84 14.34L4.69 14.14L4.56 13.93L4.44 13.7L4.34 13.47L4.25 13.24L4.18 13L4.12 12.75L4.08 12.5L4.05 12.25L4.04 12L4.05 11.75L4.08 11.5L4.12 11.25L4.18 11L4.25 10.76L4.34 10.53L4.44 10.3L4.56 10.07L4.69 9.86L4.84 9.66L5 9.46L5.17 9.28L5.36 9.1L5.55 8.94L5.76 8.8L5.97 8.66L6.19 8.55L6.42 8.44L6.66 8.35L6.9 8.28L7.14 8.22L7.39 8.18L7.64 8.16L7.9 8.15L8.15 8.16L8.4 8.18L8.65 8.22L8.89 8.28L9.13 8.35L9.37 8.44L9.6 8.55L9.82 8.66L10.04 8.8L10.24 8.94L10.44 9.1L10.62 9.28L10.79 9.46L10.95 9.66L11.1 9.86L11.23 10.07L11.35 10.3L11.45 10.53L11.54 10.76L11.62 11L11.67 11.25L11.72 11.5L11.74 11.75ZM9.37 11.9L9.36 11.81L9.34 11.71L9.32 11.62L9.29 11.53L9.26 11.44L9.22 11.35L9.17 11.26L9.12 11.18L9.07 11.1L9.01 11.03L8.94 10.96L8.87 10.89L8.79 10.83L8.72 10.77L8.63 10.72L8.55 10.68L8.46 10.64L8.37 10.6L8.28 10.57L8.18 10.55L8.09 10.54L7.99 10.53L7.9 10.52L7.8 10.53L7.7 10.54L7.61 10.55L7.51 10.57L7.42 10.6L7.33 10.64L7.24 10.68L7.16 10.72L7.08 10.77L7 10.83L6.92 10.89L6.85 10.96L6.79 11.03L6.73 11.1L6.67 11.18L6.62 11.26L6.57 11.35L6.53 11.44L6.5 11.53L6.47 11.62L6.45 11.71L6.43 11.81L6.42 11.9L6.42 12L6.42 12.1L6.43 12.19L6.45 12.29L6.47 12.38L6.5 12.47L6.53 12.56L6.57 12.65L6.62 12.74L6.67 12.82L6.73 12.9L6.79 12.97L6.85 13.04L6.92 13.11L7 13.17L7.08 13.23L7.16 13.28L7.24 13.32L7.33 13.36L7.42 13.4L7.51 13.43L7.61 13.45L7.7 13.46L7.8 13.47L7.9 13.48L7.99 13.47L8.09 13.46L8.18 13.45L8.28 13.43L8.37 13.4L8.46 13.36L8.55 13.32L8.63 13.28L8.72 13.23L8.79 13.17L8.87 13.11L8.94 13.04L9.01 12.97L9.07 12.9L9.12 12.82L9.17 12.74L9.22 12.65L9.26 12.56L9.29 12.47L9.32 12.38L9.34 12.29L9.36 12.19L9.37 12.1L9.37 12ZM17.08 12L17.07 12.25L17.04 12.5L17 12.75L16.94 13L16.87 13.24L16.78 13.47L16.68 13.7L16.56 13.93L16.43 14.14L16.28 14.34L16.12 14.54L15.95 14.72L15.76 14.9L15.57 15.06L15.36 15.2L15.15 15.34L14.93 15.45L14.7 15.56L14.46 15.65L14.22 15.72L13.98 15.78L13.73 15.82L13.48 15.84L13.22 15.85L12.97 15.84L12.72 15.82L12.47 15.78L12.23 15.72L11.99 15.65L11.75 15.56L11.52 15.45L11.3 15.34L11.08 15.2L10.88 15.06L10.68 14.9L10.5 14.72L10.33 14.54L10.17 14.34L10.02 14.14L9.89 13.93L9.77 13.7L9.67 13.47L9.58 13.24L9.5 13L9.45 12.75L9.4 12.5L9.38 12.25L9.37 12L9.38 11.75L9.4 11.5L9.45 11.25L9.5 11L9.58 10.76L9.67 10.53L9.77 10.3L9.89 10.07L10.02 9.86L10.17 9.66L10.33 9.46L10.5 9.28L10.68 9.1L10.88 8.94L11.08 8.8L11.3 8.66L11.52 8.55L11.75 8.44L11.99 8.35L12.23 8.28L12.47 8.22L12.72 8.18L12.97 8.16L13.22 8.15L13.48 8.16L13.73 8.18L13.98 8.22L14.22 8.28L14.46 8.35L14.7 8.44L14.93 8.55L15.15 8.66L15.36 8.8L15.57 8.94L15.76 9.1L15.95 9.28L16.12 9.46L16.28 9.66L16.43 9.86L16.56 10.07L16.68 10.3L16.78 10.53L16.87 10.76L16.94 11L17 11.25L17.04 11.5L17.07 11.75ZM14.7 11.9L14.69 11.81L14.67 11.71L14.65 11.62L14.62 11.53L14.59 11.44L14.55 11.35L14.5 11.26L14.45 11.18L14.39 11.1L14.33 11.03L14.27 10.96L14.2 10.89L14.12 10.83L14.04 10.77L13.96 10.72L13.88 10.68L13.79 10.64L13.7 10.6L13.61 10.57L13.51 10.55L13.42 10.54L13.32 10.53L13.22 10.52L13.13 10.53L13.03 10.54L12.94 10.55L12.84 10.57L12.75 10.6L12.66 10.64L12.57 10.68L12.49 10.72L12.4 10.77L12.33 10.83L12.25 10.89L12.18 10.96L12.11 11.03L12.05 11.1L12 11.18L11.95 11.26L11.9 11.35L11.86 11.44L11.83 11.53L11.8 11.62L11.78 11.71L11.76 11.81L11.75 11.9L11.75 12L11.75 12.1L11.76 12.19L11.78 12.29L11.8 12.38L11.83 12.47L11.86 12.56L11.9 12.65L11.95 12.74L12 12.82L12.05 12.9L12.11 12.97L12.18 13.04L12.25 13.11L12.33 13.17L12.4 13.23L12.49 13.28L12.57 13.32L12.66 13.36L12.75 13.4L12.84 13.43L12.94 13.45L13.03 13.46L13.13 13.47L13.22 13.48L13.32 13.47L13.42 13.46L13.51 13.45L13.61 13.43L13.7 13.4L13.79 13.36L13.88 13.32L13.96 13.28L14.04 13.23L14.12 13.17L14.2 13.11L14.27 13.04L14.33 12.97L14.39 12.9L14.45 12.82L14.5 12.74L14.55 12.65L14.59 12.56L14.62 12.47L14.65 12.38L14.67 12.29L14.69 12.19L14.7 12.1L14.7 12Z"
    readonly property string markLarge: "M11.5 12L11.49 12.24L11.47 12.47L11.43 12.7L11.37 12.93L11.3 13.16L11.22 13.38L11.12 13.59L11.01 13.8L10.89 14L10.75 14.19L10.6 14.37L10.44 14.55L10.27 14.71L10.09 14.86L9.9 14.99L9.7 15.12L9.49 15.23L9.27 15.33L9.05 15.41L8.83 15.48L8.6 15.53L8.37 15.57L8.13 15.59L7.9 15.6L7.66 15.59L7.43 15.57L7.19 15.53L6.96 15.48L6.74 15.41L6.52 15.33L6.3 15.23L6.1 15.12L5.9 14.99L5.7 14.86L5.52 14.71L5.35 14.55L5.19 14.37L5.04 14.19L4.9 14L4.78 13.8L4.67 13.59L4.57 13.38L4.49 13.16L4.42 12.93L4.37 12.7L4.33 12.47L4.3 12.24L4.3 12L4.3 11.76L4.33 11.53L4.37 11.3L4.42 11.07L4.49 10.84L4.57 10.62L4.67 10.41L4.78 10.2L4.9 10L5.04 9.81L5.19 9.63L5.35 9.45L5.52 9.29L5.7 9.14L5.9 9.01L6.1 8.88L6.3 8.77L6.52 8.67L6.74 8.59L6.96 8.52L7.19 8.47L7.43 8.43L7.66 8.41L7.9 8.4L8.13 8.41L8.37 8.43L8.6 8.47L8.83 8.52L9.05 8.59L9.27 8.67L9.49 8.77L9.7 8.88L9.9 9.01L10.09 9.14L10.27 9.29L10.44 9.45L10.6 9.63L10.75 9.81L10.89 10L11.01 10.2L11.12 10.41L11.22 10.62L11.3 10.84L11.37 11.07L11.43 11.3L11.47 11.53L11.49 11.76ZM9.62 11.89L9.61 11.77L9.59 11.66L9.57 11.55L9.53 11.44L9.49 11.34L9.45 11.24L9.39 11.14L9.33 11.04L9.27 10.95L9.2 10.86L9.12 10.78L9.04 10.7L8.95 10.63L8.86 10.56L8.76 10.5L8.66 10.45L8.56 10.4L8.45 10.36L8.34 10.33L8.23 10.31L8.12 10.29L8.01 10.28L7.9 10.27L7.78 10.28L7.67 10.29L7.56 10.31L7.45 10.33L7.34 10.36L7.23 10.4L7.13 10.45L7.03 10.5L6.94 10.56L6.84 10.63L6.76 10.7L6.67 10.78L6.6 10.86L6.53 10.95L6.46 11.04L6.4 11.14L6.35 11.24L6.3 11.34L6.26 11.44L6.23 11.55L6.2 11.66L6.18 11.77L6.17 11.89L6.17 12L6.17 12.11L6.18 12.23L6.2 12.34L6.23 12.45L6.26 12.56L6.3 12.66L6.35 12.76L6.4 12.86L6.46 12.96L6.53 13.05L6.6 13.14L6.67 13.22L6.76 13.3L6.84 13.37L6.94 13.44L7.03 13.5L7.13 13.55L7.23 13.6L7.34 13.64L7.45 13.67L7.56 13.69L7.67 13.71L7.78 13.72L7.9 13.73L8.01 13.72L8.12 13.71L8.23 13.69L8.34 13.67L8.45 13.64L8.56 13.6L8.66 13.55L8.76 13.5L8.86 13.44L8.95 13.37L9.04 13.3L9.12 13.22L9.2 13.14L9.27 13.05L9.33 12.96L9.39 12.86L9.45 12.76L9.49 12.66L9.53 12.56L9.57 12.45L9.59 12.34L9.61 12.23L9.62 12.11L9.62 12ZM16.82 12L16.82 12.24L16.79 12.47L16.75 12.7L16.7 12.93L16.63 13.16L16.55 13.38L16.45 13.59L16.34 13.8L16.22 14L16.08 14.19L15.93 14.37L15.77 14.55L15.6 14.71L15.42 14.86L15.22 14.99L15.02 15.12L14.82 15.23L14.6 15.33L14.38 15.41L14.16 15.48L13.93 15.53L13.69 15.57L13.46 15.59L13.22 15.6L12.99 15.59L12.75 15.57L12.52 15.53L12.29 15.48L12.07 15.41L11.85 15.33L11.63 15.23L11.42 15.12L11.22 14.99L11.03 14.86L10.85 14.71L10.68 14.55L10.52 14.37L10.37 14.19L10.23 14L10.11 13.8L10 13.59L9.9 13.38L9.82 13.16L9.75 12.93L9.69 12.7L9.65 12.47L9.63 12.24L9.62 12L9.63 11.76L9.65 11.53L9.69 11.3L9.75 11.07L9.82 10.84L9.9 10.62L10 10.41L10.11 10.2L10.23 10L10.37 9.81L10.52 9.63L10.68 9.45L10.85 9.29L11.03 9.14L11.22 9.01L11.42 8.88L11.63 8.77L11.85 8.67L12.07 8.59L12.29 8.52L12.52 8.47L12.75 8.43L12.99 8.41L13.22 8.4L13.46 8.41L13.69 8.43L13.93 8.47L14.16 8.52L14.38 8.59L14.6 8.67L14.82 8.77L15.02 8.88L15.22 9.01L15.42 9.14L15.6 9.29L15.77 9.45L15.93 9.63L16.08 9.81L16.22 10L16.34 10.2L16.45 10.41L16.55 10.62L16.63 10.84L16.7 11.07L16.75 11.3L16.79 11.53L16.82 11.76ZM14.95 11.89L14.94 11.77L14.92 11.66L14.89 11.55L14.86 11.44L14.82 11.34L14.77 11.24L14.72 11.14L14.66 11.04L14.59 10.95L14.52 10.86L14.45 10.78L14.36 10.7L14.28 10.63L14.18 10.56L14.09 10.5L13.99 10.45L13.89 10.4L13.78 10.36L13.67 10.33L13.56 10.31L13.45 10.29L13.34 10.28L13.22 10.27L13.11 10.28L13 10.29L12.89 10.31L12.78 10.33L12.67 10.36L12.56 10.4L12.46 10.45L12.36 10.5L12.26 10.56L12.17 10.63L12.08 10.7L12 10.78L11.92 10.86L11.85 10.95L11.79 11.04L11.73 11.14L11.67 11.24L11.63 11.34L11.59 11.44L11.55 11.55L11.53 11.66L11.51 11.77L11.5 11.89L11.5 12L11.5 12.11L11.51 12.23L11.53 12.34L11.55 12.45L11.59 12.56L11.63 12.66L11.67 12.76L11.73 12.86L11.79 12.96L11.85 13.05L11.92 13.14L12 13.22L12.08 13.3L12.17 13.37L12.26 13.44L12.36 13.5L12.46 13.55L12.56 13.6L12.67 13.64L12.78 13.67L12.89 13.69L13 13.71L13.11 13.72L13.22 13.73L13.34 13.72L13.45 13.71L13.56 13.69L13.67 13.67L13.78 13.64L13.89 13.6L13.99 13.55L14.09 13.5L14.18 13.44L14.28 13.37L14.36 13.3L14.45 13.22L14.52 13.14L14.59 13.05L14.66 12.96L14.72 12.86L14.77 12.76L14.82 12.66L14.86 12.56L14.89 12.45L14.92 12.34L14.94 12.23L14.95 12.11L14.95 12Z"
    // Brand marks, from Simple Icons (CC0).
    readonly property string brandDiscord: "M20.317 4.3698a19.7913 19.7913 0 00-4.8851-1.5152.0741.0741 0 00-.0785.0371c-.211.3753-.4447.8648-.6083 1.2495-1.8447-.2762-3.68-.2762-5.4868 0-.1636-.3933-.4058-.8742-.6177-1.2495a.077.077 0 00-.0785-.037 19.7363 19.7363 0 00-4.8852 1.515.0699.0699 0 00-.0321.0277C.5334 9.0458-.319 13.5799.0992 18.0578a.0824.0824 0 00.0312.0561c2.0528 1.5076 4.0413 2.4228 5.9929 3.0294a.0777.0777 0 00.0842-.0276c.4616-.6304.8731-1.2952 1.226-1.9942a.076.076 0 00-.0416-.1057c-.6528-.2476-1.2743-.5495-1.8722-.8923a.077.077 0 01-.0076-.1277c.1258-.0943.2517-.1923.3718-.2914a.0743.0743 0 01.0776-.0105c3.9278 1.7933 8.18 1.7933 12.0614 0a.0739.0739 0 01.0785.0095c.1202.099.246.1981.3728.2924a.077.077 0 01-.0066.1276 12.2986 12.2986 0 01-1.873.8914.0766.0766 0 00-.0407.1067c.3604.698.7719 1.3628 1.225 1.9932a.076.076 0 00.0842.0286c1.961-.6067 3.9495-1.5219 6.0023-3.0294a.077.077 0 00.0313-.0552c.5004-5.177-.8382-9.6739-3.5485-13.6604a.061.061 0 00-.0312-.0286zM8.02 15.3312c-1.1825 0-2.1569-1.0857-2.1569-2.419 0-1.3332.9555-2.4189 2.157-2.4189 1.2108 0 2.1757 1.0952 2.1568 2.419 0 1.3332-.9555 2.4189-2.1569 2.4189zm7.9748 0c-1.1825 0-2.1569-1.0857-2.1569-2.419 0-1.3332.9554-2.4189 2.1569-2.4189 1.2108 0 2.1757 1.0952 2.1568 2.419 0 1.3332-.946 2.4189-2.1568 2.4189Z"
    readonly property string brandGitHub: "M12 .297c-6.63 0-12 5.373-12 12 0 5.303 3.438 9.8 8.205 11.385.6.113.82-.258.82-.577 0-.285-.01-1.04-.015-2.04-3.338.724-4.042-1.61-4.042-1.61C4.422 18.07 3.633 17.7 3.633 17.7c-1.087-.744.084-.729.084-.729 1.205.084 1.838 1.236 1.838 1.236 1.07 1.835 2.809 1.305 3.495.998.108-.776.417-1.305.76-1.605-2.665-.3-5.466-1.332-5.466-5.93 0-1.31.465-2.38 1.235-3.22-.135-.303-.54-1.523.105-3.176 0 0 1.005-.322 3.3 1.23.96-.267 1.98-.399 3-.405 1.02.006 2.04.138 3 .405 2.28-1.552 3.285-1.23 3.285-1.23.645 1.653.24 2.873.12 3.176.765.84 1.23 1.91 1.23 3.22 0 4.61-2.805 5.625-5.475 5.92.42.36.81 1.096.81 2.22 0 1.606-.015 2.896-.015 3.286 0 .315.21.69.825.57C20.565 22.092 24 17.592 24 12.297c0-6.627-5.373-12-12-12"
    readonly property string brandX: "M18.901 1.153h3.68l-8.04 9.19L24 22.846h-7.406l-5.8-7.584-6.638 7.584H.474l8.6-9.83L0 1.154h7.594l5.243 6.932ZM17.61 20.644h2.039L6.486 3.24H4.298Z"
}
