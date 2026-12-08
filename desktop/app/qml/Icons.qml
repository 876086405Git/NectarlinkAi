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
    readonly property string mark: "M13.57 12L13.55 12.38L13.52 12.75L13.46 13.12L13.37 13.49L13.26 13.85L13.13 14.21L12.97 14.55L12.79 14.88L12.6 15.2L12.38 15.51L12.14 15.8L11.88 16.08L11.6 16.33L11.31 16.57L11.01 16.79L10.69 16.99L10.35 17.17L10.01 17.32L9.66 17.46L9.3 17.57L8.93 17.65L8.56 17.71L8.18 17.75L7.8 17.76L7.43 17.75L7.05 17.71L6.68 17.65L6.31 17.57L5.95 17.46L5.6 17.32L5.25 17.17L4.92 16.99L4.6 16.79L4.29 16.57L4 16.33L3.73 16.08L3.47 15.8L3.23 15.51L3.01 15.2L2.81 14.88L2.63 14.55L2.48 14.21L2.35 13.85L2.24 13.49L2.15 13.12L2.09 12.75L2.05 12.38L2.04 12L2.05 11.62L2.09 11.25L2.15 10.88L2.24 10.51L2.35 10.15L2.48 9.79L2.63 9.45L2.81 9.12L3.01 8.8L3.23 8.49L3.47 8.2L3.73 7.92L4 7.67L4.29 7.43L4.6 7.21L4.92 7.01L5.25 6.83L5.6 6.68L5.95 6.54L6.31 6.43L6.68 6.35L7.05 6.29L7.43 6.25L7.8 6.24L8.18 6.25L8.56 6.29L8.93 6.35L9.3 6.43L9.66 6.54L10.01 6.68L10.35 6.83L10.69 7.01L11.01 7.21L11.31 7.43L11.6 7.67L11.88 7.92L12.14 8.2L12.38 8.49L12.6 8.8L12.79 9.12L12.97 9.45L13.13 9.79L13.26 10.15L13.37 10.51L13.46 10.88L13.52 11.25L13.55 11.62ZM10.43 11.83L10.41 11.66L10.38 11.49L10.34 11.32L10.29 11.15L10.23 10.99L10.16 10.84L10.08 10.69L9.99 10.54L9.89 10.4L9.78 10.27L9.66 10.14L9.54 10.02L9.4 9.91L9.26 9.81L9.12 9.72L8.97 9.64L8.81 9.57L8.65 9.51L8.48 9.46L8.32 9.42L8.15 9.39L7.98 9.38L7.8 9.37L7.63 9.38L7.46 9.39L7.29 9.42L7.12 9.46L6.96 9.51L6.8 9.57L6.64 9.64L6.49 9.72L6.34 9.81L6.2 9.91L6.07 10.02L5.94 10.14L5.83 10.27L5.72 10.4L5.62 10.54L5.53 10.69L5.44 10.84L5.37 10.99L5.31 11.15L5.26 11.32L5.22 11.49L5.2 11.66L5.18 11.83L5.17 12L5.18 12.17L5.2 12.34L5.22 12.51L5.26 12.68L5.31 12.85L5.37 13.01L5.44 13.16L5.53 13.31L5.62 13.46L5.72 13.6L5.83 13.73L5.94 13.86L6.07 13.98L6.2 14.09L6.34 14.19L6.49 14.28L6.64 14.36L6.8 14.43L6.96 14.49L7.12 14.54L7.29 14.58L7.46 14.61L7.63 14.62L7.8 14.63L7.98 14.62L8.15 14.61L8.32 14.58L8.48 14.54L8.65 14.49L8.81 14.43L8.97 14.36L9.12 14.28L9.26 14.19L9.4 14.09L9.54 13.98L9.66 13.86L9.78 13.73L9.89 13.6L9.99 13.46L10.08 13.31L10.16 13.16L10.23 13.01L10.29 12.85L10.34 12.68L10.38 12.51L10.41 12.34L10.43 12.17L10.43 12ZM21.96 12L21.95 12.38L21.91 12.75L21.85 13.12L21.76 13.49L21.65 13.85L21.52 14.21L21.37 14.55L21.19 14.88L20.99 15.2L20.77 15.51L20.53 15.8L20.27 16.08L20 16.33L19.71 16.57L19.4 16.79L19.08 16.99L18.75 17.17L18.4 17.32L18.05 17.46L17.69 17.57L17.32 17.65L16.95 17.71L16.57 17.75L16.2 17.76L15.82 17.75L15.44 17.71L15.07 17.65L14.7 17.57L14.34 17.46L13.99 17.32L13.65 17.17L13.31 16.99L12.99 16.79L12.69 16.57L12.4 16.33L12.12 16.08L11.86 15.8L11.62 15.51L11.4 15.2L11.21 14.88L11.03 14.55L10.87 14.21L10.74 13.85L10.63 13.49L10.54 13.12L10.48 12.75L10.45 12.38L10.43 12L10.45 11.62L10.48 11.25L10.54 10.88L10.63 10.51L10.74 10.15L10.87 9.79L11.03 9.45L11.21 9.12L11.4 8.8L11.62 8.49L11.86 8.2L12.12 7.92L12.4 7.67L12.69 7.43L12.99 7.21L13.31 7.01L13.65 6.83L13.99 6.68L14.34 6.54L14.7 6.43L15.07 6.35L15.44 6.29L15.82 6.25L16.2 6.24L16.57 6.25L16.95 6.29L17.32 6.35L17.69 6.43L18.05 6.54L18.4 6.68L18.75 6.83L19.08 7.01L19.4 7.21L19.71 7.43L20 7.67L20.27 7.92L20.53 8.2L20.77 8.49L20.99 8.8L21.19 9.12L21.37 9.45L21.52 9.79L21.65 10.15L21.76 10.51L21.85 10.88L21.91 11.25L21.95 11.62ZM18.82 11.83L18.8 11.66L18.78 11.49L18.74 11.32L18.69 11.15L18.63 10.99L18.56 10.84L18.47 10.69L18.38 10.54L18.28 10.4L18.17 10.27L18.06 10.14L17.93 10.02L17.8 9.91L17.66 9.81L17.51 9.72L17.36 9.64L17.2 9.57L17.04 9.51L16.88 9.46L16.71 9.42L16.54 9.39L16.37 9.38L16.2 9.37L16.02 9.38L15.85 9.39L15.68 9.42L15.52 9.46L15.35 9.51L15.19 9.57L15.03 9.64L14.88 9.72L14.74 9.81L14.6 9.91L14.46 10.02L14.34 10.14L14.22 10.27L14.11 10.4L14.01 10.54L13.92 10.69L13.84 10.84L13.77 10.99L13.71 11.15L13.66 11.32L13.62 11.49L13.59 11.66L13.57 11.83L13.57 12L13.57 12.17L13.59 12.34L13.62 12.51L13.66 12.68L13.71 12.85L13.77 13.01L13.84 13.16L13.92 13.31L14.01 13.46L14.11 13.6L14.22 13.73L14.34 13.86L14.46 13.98L14.6 14.09L14.74 14.19L14.88 14.28L15.03 14.36L15.19 14.43L15.35 14.49L15.52 14.54L15.68 14.58L15.85 14.61L16.02 14.62L16.2 14.63L16.37 14.62L16.54 14.61L16.71 14.58L16.88 14.54L17.04 14.49L17.2 14.43L17.36 14.36L17.51 14.28L17.66 14.19L17.8 14.09L17.93 13.98L18.06 13.86L18.17 13.73L18.28 13.6L18.38 13.46L18.47 13.31L18.56 13.16L18.63 13.01L18.69 12.85L18.74 12.68L18.78 12.51L18.8 12.34L18.82 12.17L18.83 12Z"
    readonly property string markLarge: "M13.22 12L13.21 12.37L13.18 12.73L13.12 13.09L13.03 13.45L12.93 13.8L12.8 14.14L12.65 14.47L12.47 14.8L12.28 15.11L12.07 15.4L11.84 15.69L11.59 15.95L11.32 16.2L11.04 16.44L10.74 16.65L10.43 16.84L10.1 17.01L9.77 17.17L9.43 17.29L9.08 17.4L8.72 17.48L8.36 17.54L8 17.58L7.63 17.59L7.27 17.58L6.9 17.54L6.54 17.48L6.18 17.4L5.83 17.29L5.49 17.17L5.16 17.01L4.84 16.84L4.53 16.65L4.23 16.44L3.94 16.2L3.68 15.95L3.43 15.69L3.2 15.4L2.98 15.11L2.79 14.8L2.62 14.47L2.47 14.14L2.34 13.8L2.23 13.45L2.15 13.09L2.09 12.73L2.05 12.37L2.04 12L2.05 11.63L2.09 11.27L2.15 10.91L2.23 10.55L2.34 10.2L2.47 9.86L2.62 9.53L2.79 9.2L2.98 8.89L3.2 8.6L3.43 8.31L3.68 8.05L3.94 7.8L4.23 7.56L4.53 7.35L4.84 7.16L5.16 6.99L5.49 6.83L5.83 6.71L6.18 6.6L6.54 6.52L6.9 6.46L7.27 6.42L7.63 6.41L8 6.42L8.36 6.46L8.72 6.52L9.08 6.6L9.43 6.71L9.77 6.83L10.1 6.99L10.43 7.16L10.74 7.35L11.04 7.56L11.32 7.8L11.59 8.05L11.84 8.31L12.07 8.6L12.28 8.89L12.47 9.2L12.65 9.53L12.8 9.86L12.93 10.2L13.03 10.55L13.12 10.91L13.18 11.27L13.21 11.63ZM10.77 11.79L10.75 11.59L10.72 11.39L10.67 11.19L10.61 10.99L10.54 10.8L10.45 10.61L10.36 10.43L10.25 10.25L10.13 10.09L10 9.93L9.86 9.78L9.71 9.64L9.55 9.5L9.38 9.38L9.2 9.28L9.02 9.18L8.84 9.09L8.64 9.02L8.45 8.96L8.25 8.92L8.04 8.88L7.84 8.86L7.63 8.85L7.43 8.86L7.22 8.88L7.02 8.92L6.82 8.96L6.62 9.02L6.43 9.09L6.24 9.18L6.06 9.28L5.88 9.38L5.72 9.5L5.56 9.64L5.41 9.78L5.27 9.93L5.14 10.09L5.02 10.25L4.91 10.43L4.81 10.61L4.73 10.8L4.65 10.99L4.59 11.19L4.55 11.39L4.51 11.59L4.49 11.79L4.49 12L4.49 12.21L4.51 12.41L4.55 12.61L4.59 12.81L4.65 13.01L4.73 13.2L4.81 13.39L4.91 13.57L5.02 13.75L5.14 13.91L5.27 14.07L5.41 14.22L5.56 14.36L5.72 14.5L5.88 14.62L6.06 14.72L6.24 14.82L6.43 14.91L6.62 14.98L6.82 15.04L7.02 15.08L7.22 15.12L7.43 15.14L7.63 15.15L7.84 15.14L8.04 15.12L8.25 15.08L8.45 15.04L8.64 14.98L8.84 14.91L9.02 14.82L9.2 14.72L9.38 14.62L9.55 14.5L9.71 14.36L9.86 14.22L10 14.07L10.13 13.91L10.25 13.75L10.36 13.57L10.45 13.39L10.54 13.2L10.61 13.01L10.67 12.81L10.72 12.61L10.75 12.41L10.77 12.21L10.78 12ZM21.96 12L21.95 12.37L21.91 12.73L21.85 13.09L21.77 13.45L21.66 13.8L21.53 14.14L21.38 14.47L21.21 14.8L21.02 15.11L20.8 15.4L20.57 15.69L20.32 15.95L20.06 16.2L19.77 16.44L19.47 16.65L19.16 16.84L18.84 17.01L18.51 17.17L18.17 17.29L17.82 17.4L17.46 17.48L17.1 17.54L16.73 17.58L16.37 17.59L16 17.58L15.64 17.54L15.28 17.48L14.92 17.4L14.57 17.29L14.23 17.17L13.9 17.01L13.57 16.84L13.26 16.65L12.96 16.44L12.68 16.2L12.41 15.95L12.16 15.69L11.93 15.4L11.72 15.11L11.53 14.8L11.35 14.47L11.2 14.14L11.07 13.8L10.97 13.45L10.88 13.09L10.82 12.73L10.79 12.37L10.78 12L10.79 11.63L10.82 11.27L10.88 10.91L10.97 10.55L11.07 10.2L11.2 9.86L11.35 9.53L11.53 9.2L11.72 8.89L11.93 8.6L12.16 8.31L12.41 8.05L12.68 7.8L12.96 7.56L13.26 7.35L13.57 7.16L13.9 6.99L14.23 6.83L14.57 6.71L14.92 6.6L15.28 6.52L15.64 6.46L16 6.42L16.37 6.41L16.73 6.42L17.1 6.46L17.46 6.52L17.82 6.6L18.17 6.71L18.51 6.83L18.84 6.99L19.16 7.16L19.47 7.35L19.77 7.56L20.06 7.8L20.32 8.05L20.57 8.31L20.8 8.6L21.02 8.89L21.21 9.2L21.38 9.53L21.53 9.86L21.66 10.2L21.77 10.55L21.85 10.91L21.91 11.27L21.95 11.63ZM19.51 11.79L19.49 11.59L19.45 11.39L19.41 11.19L19.35 10.99L19.27 10.8L19.19 10.61L19.09 10.43L18.98 10.25L18.86 10.09L18.73 9.93L18.59 9.78L18.44 9.64L18.28 9.5L18.12 9.38L17.94 9.28L17.76 9.18L17.57 9.09L17.38 9.02L17.18 8.96L16.98 8.92L16.78 8.88L16.57 8.86L16.37 8.85L16.16 8.86L15.96 8.88L15.75 8.92L15.55 8.96L15.36 9.02L15.16 9.09L14.98 9.18L14.8 9.28L14.62 9.38L14.45 9.5L14.29 9.64L14.14 9.78L14 9.93L13.87 10.09L13.75 10.25L13.64 10.43L13.55 10.61L13.46 10.8L13.39 10.99L13.33 11.19L13.28 11.39L13.25 11.59L13.23 11.79L13.22 12L13.23 12.21L13.25 12.41L13.28 12.61L13.33 12.81L13.39 13.01L13.46 13.2L13.55 13.39L13.64 13.57L13.75 13.75L13.87 13.91L14 14.07L14.14 14.22L14.29 14.36L14.45 14.5L14.62 14.62L14.8 14.72L14.98 14.82L15.16 14.91L15.36 14.98L15.55 15.04L15.75 15.08L15.96 15.12L16.16 15.14L16.37 15.15L16.57 15.14L16.78 15.12L16.98 15.08L17.18 15.04L17.38 14.98L17.57 14.91L17.76 14.82L17.94 14.72L18.12 14.62L18.28 14.5L18.44 14.36L18.59 14.22L18.73 14.07L18.86 13.91L18.98 13.75L19.09 13.57L19.19 13.39L19.27 13.2L19.35 13.01L19.41 12.81L19.45 12.61L19.49 12.41L19.51 12.21L19.51 12Z"
    // Brand marks, from Simple Icons (CC0).
    readonly property string brandDiscord: "M20.317 4.3698a19.7913 19.7913 0 00-4.8851-1.5152.0741.0741 0 00-.0785.0371c-.211.3753-.4447.8648-.6083 1.2495-1.8447-.2762-3.68-.2762-5.4868 0-.1636-.3933-.4058-.8742-.6177-1.2495a.077.077 0 00-.0785-.037 19.7363 19.7363 0 00-4.8852 1.515.0699.0699 0 00-.0321.0277C.5334 9.0458-.319 13.5799.0992 18.0578a.0824.0824 0 00.0312.0561c2.0528 1.5076 4.0413 2.4228 5.9929 3.0294a.0777.0777 0 00.0842-.0276c.4616-.6304.8731-1.2952 1.226-1.9942a.076.076 0 00-.0416-.1057c-.6528-.2476-1.2743-.5495-1.8722-.8923a.077.077 0 01-.0076-.1277c.1258-.0943.2517-.1923.3718-.2914a.0743.0743 0 01.0776-.0105c3.9278 1.7933 8.18 1.7933 12.0614 0a.0739.0739 0 01.0785.0095c.1202.099.246.1981.3728.2924a.077.077 0 01-.0066.1276 12.2986 12.2986 0 01-1.873.8914.0766.0766 0 00-.0407.1067c.3604.698.7719 1.3628 1.225 1.9932a.076.076 0 00.0842.0286c1.961-.6067 3.9495-1.5219 6.0023-3.0294a.077.077 0 00.0313-.0552c.5004-5.177-.8382-9.6739-3.5485-13.6604a.061.061 0 00-.0312-.0286zM8.02 15.3312c-1.1825 0-2.1569-1.0857-2.1569-2.419 0-1.3332.9555-2.4189 2.157-2.4189 1.2108 0 2.1757 1.0952 2.1568 2.419 0 1.3332-.9555 2.4189-2.1569 2.4189zm7.9748 0c-1.1825 0-2.1569-1.0857-2.1569-2.419 0-1.3332.9554-2.4189 2.1569-2.4189 1.2108 0 2.1757 1.0952 2.1568 2.419 0 1.3332-.946 2.4189-2.1568 2.4189Z"
    readonly property string brandGitHub: "M12 .297c-6.63 0-12 5.373-12 12 0 5.303 3.438 9.8 8.205 11.385.6.113.82-.258.82-.577 0-.285-.01-1.04-.015-2.04-3.338.724-4.042-1.61-4.042-1.61C4.422 18.07 3.633 17.7 3.633 17.7c-1.087-.744.084-.729.084-.729 1.205.084 1.838 1.236 1.838 1.236 1.07 1.835 2.809 1.305 3.495.998.108-.776.417-1.305.76-1.605-2.665-.3-5.466-1.332-5.466-5.93 0-1.31.465-2.38 1.235-3.22-.135-.303-.54-1.523.105-3.176 0 0 1.005-.322 3.3 1.23.96-.267 1.98-.399 3-.405 1.02.006 2.04.138 3 .405 2.28-1.552 3.285-1.23 3.285-1.23.645 1.653.24 2.873.12 3.176.765.84 1.23 1.91 1.23 3.22 0 4.61-2.805 5.625-5.475 5.92.42.36.81 1.096.81 2.22 0 1.606-.015 2.896-.015 3.286 0 .315.21.69.825.57C20.565 22.092 24 17.592 24 12.297c0-6.627-5.373-12-12-12"
    readonly property string brandX: "M18.901 1.153h3.68l-8.04 9.19L24 22.846h-7.406l-5.8-7.584-6.638 7.584H.474l8.6-9.83L0 1.154h7.594l5.243 6.932ZM17.61 20.644h2.039L6.486 3.24H4.298Z"
}
