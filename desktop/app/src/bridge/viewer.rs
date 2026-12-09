// SPDX-License-Identifier: GPL-3.0-or-later
//! QML's way into [`crate::pc_viewer`]: controlling another PC.
//!
//! The window itself is a `VideoView` on the session's stream, as a phone's
//! mirror window is; what is new is where the input comes from (this PC's own
//! mouse and keyboard, not a touch screen) and that it moves the pointer
//! relatively.

use std::pin::Pin;

use cxx_qt_lib::QString;

#[cxx_qt::bridge]
pub mod qobject {
    unsafe extern "C++" {
        include!("cxx-qt-lib/qstring.h");
        type QString = cxx_qt_lib::QString;
    }

    unsafe extern "RustQt" {
        #[qobject]
        #[qml_element]
        #[qml_singleton]
        /// Whether this PC is controlling another one, and which.
        #[qproperty(bool, active)]
        /// The PC being controlled, or "".
        #[qproperty(QString, device)]
        type Viewer = super::ViewerRust;
    }

    impl cxx_qt::Threading for Viewer {}
    impl cxx_qt::Initialize for Viewer {}

    unsafe extern "RustQt" {
        /// Starts controlling `device`: asks it for its screen. Its user is
        /// asked there unless they already allowed this PC.
        #[qinvokable]
        fn start(self: Pin<&mut Viewer>, device: &QString);
        /// Stops, letting go of every button first.
        #[qinvokable]
        fn stop(self: Pin<&mut Viewer>);
        /// The pointer moved by `dx`, `dy` pixels, as this PC's mouse reported.
        #[qinvokable]
        #[cxx_name = "pointerMoved"]
        fn pointer_moved(self: &Viewer, dx: f32, dy: f32);
        /// A mouse button at `x`, `y` (fractions of the picture shown).
        #[qinvokable]
        fn button(self: &Viewer, button: &QString, action: &QString, x: f32, y: f32);
        /// The wheel at `x`, `y`, in notches (positive: down / right).
        #[qinvokable]
        fn scrolled(self: &Viewer, dx: f32, dy: f32, x: f32, y: f32);
        /// A key: `name` as the far PC calls it, `mods` a comma-separated list
        /// of "ctrl", "alt", "shift", "win".
        #[qinvokable]
        fn key(self: &Viewer, name: &QString, mods: &QString);
        /// Typed text, into whatever has the focus on the far PC.
        #[qinvokable]
        fn text(self: &Viewer, text: &QString);
        /// Brings the properties up to date with the viewer.
        #[qinvokable]
        fn refresh(self: Pin<&mut Viewer>);
        /// The far PC's screens, as JSON: `[{ id, width, height, primary }]`.
        #[qinvokable]
        fn displays(self: &Viewer) -> QString;
        /// Asks the far PC which screens it has.
        #[qinvokable]
        #[cxx_name = "askDisplays"]
        fn ask_displays(self: &Viewer);
        /// Shows screen `id`, or the main one when `id` is -1.
        #[qinvokable]
        #[cxx_name = "showDisplay"]
        fn show_display(self: &Viewer, id: i32);
    }
}

#[derive(Default)]
pub struct ViewerRust {
    active: bool,
    device: QString,
}

impl cxx_qt::Initialize for qobject::Viewer {
    fn initialize(self: Pin<&mut Self>) {
        qobject::Viewer::refresh(self);
    }
}

impl qobject::Viewer {
    pub fn start(self: Pin<&mut Self>, device: &QString) {
        let Ok(device) = String::from(device).parse() else { return };
        crate::pc_viewer::start(device);
        qobject::Viewer::refresh(self);
    }

    pub fn stop(self: Pin<&mut Self>) {
        crate::pc_viewer::stop();
        qobject::Viewer::refresh(self);
    }

    pub fn pointer_moved(self: &Self, dx: f32, dy: f32) {
        crate::pc_viewer::pointer_moved(dx, dy);
    }

    pub fn button(self: &Self, button: &QString, action: &QString, x: f32, y: f32) {
        use nectarlink_core::{ButtonAction, MouseButton};
        let button = match String::from(button).as_str() {
            "right" => MouseButton::Right,
            "middle" => MouseButton::Middle,
            _ => MouseButton::Left,
        };
        let action = match String::from(action).as_str() {
            "down" => ButtonAction::Down,
            "up" => ButtonAction::Up,
            _ => ButtonAction::Click,
        };
        crate::pc_viewer::button(button, action, x, y);
    }

    pub fn scrolled(self: &Self, dx: f32, dy: f32, x: f32, y: f32) {
        crate::pc_viewer::scrolled(dx, dy, x, y);
    }

    pub fn key(self: &Self, name: &QString, mods: &QString) {
        use nectarlink_core::KeyMod;
        let mut held = Vec::new();
        for part in String::from(mods).split(',') {
            match part.trim() {
                "ctrl" => held.push(KeyMod::Ctrl),
                "alt" => held.push(KeyMod::Alt),
                "shift" => held.push(KeyMod::Shift),
                "win" => held.push(KeyMod::Win),
                _ => {}
            }
        }
        crate::pc_viewer::key(&String::from(name), &held);
    }

    pub fn text(self: &Self, text: &QString) {
        crate::pc_viewer::text(&String::from(text));
    }

    pub fn displays(self: &Self) -> QString {
        let screens: Vec<serde_json::Value> = crate::pc_viewer::displays()
            .into_iter()
            .map(|d| {
                serde_json::json!({
                    "id": d.id,
                    "width": d.width,
                    "height": d.height,
                    "primary": d.primary,
                })
            })
            .collect();
        QString::from(&serde_json::Value::Array(screens).to_string())
    }

    pub fn ask_displays(self: &Self) {
        crate::pc_viewer::ask_displays();
    }

    pub fn show_display(self: &Self, id: i32) {
        crate::pc_viewer::show_display(if id < 0 { None } else { Some(id as u32) });
    }

    pub fn refresh(mut self: Pin<&mut Self>) {
        let active = crate::pc_viewer::is_active();
        if self.active != active {
            self.as_mut().set_active(active);
        }
        let device = crate::pc_viewer::device().map(|d| d.to_string()).unwrap_or_default();
        if String::from(&self.device) != device {
            self.as_mut().set_device(QString::from(&device));
        }
    }
}
