// SPDX-License-Identifier: GPL-3.0-or-later
//! Controls another PC: shows its screen and sends this PC's mouse and keyboard
//! back over the same `mirror` / `video` channel a phone uses.
//!
//! What a viewer does that a phone does not: it moves the pointer relatively
//! (`MirrorInput::Move`) instead of tapping absolute points, and it sends right
//! and middle clicks (`MirrorInput::Button`). The PC being controlled already
//! answers both (`pc_mirror::handle_input`), and its `remote_input` toggle, off
//! by default, decides whether its mouse and keyboard may be driven at all.
//!
//! Nothing here touches the file system: a session carries screen pixels and
//! input events only, so `storage` and `remote_files` stay as they are.

#[cfg(any(windows, target_os = "linux"))]
mod imp {
    use std::sync::Mutex;
    use std::sync::atomic::{AtomicBool, Ordering};

    use nectarlink_core::{
        ButtonAction, DeviceId, KeyMod, MirrorInput, MirrorStart, MouseButton,
    };

    /// The pointer moves a viewer sends at most this often, in milliseconds:
    /// a mouse reports at up to 1000 Hz, and each report would be a message.
    /// 8 ms keeps a fast drag smooth (125 Hz) without flooding the link.
    const MOVE_INTERVAL_MS: u64 = 8;

    /// The pointer speed a viewer applies to its own movement, in percent.
    /// 100 sends the pixels the mouse reported; more than that would make the
    /// far pointer race ahead of the near one.
    const POINTER_SPEED: f32 = 100.0;

    /// What this PC is controlling, if anything. One at a time: two screens
    /// driven from one keyboard would fight over the focus.
    static VIEWING: Mutex<Option<Viewing>> = Mutex::new(None);

    /// Whether a session is up, for the UI to show its window.
    static ACTIVE: AtomicBool = AtomicBool::new(false);

    struct Viewing {
        device: DeviceId,
        /// Held buttons, so they are let go when the session ends: a button
        /// pressed on the far PC and never released stays down there.
        left: bool,
        right: bool,
        middle: bool,
        /// When the pointer last went out, for [`MOVE_INTERVAL_MS`].
        last_move: std::time::Instant,
        /// Movement left over from the last send, in pixels: a mouse that
        /// moves less than a pixel at a time still adds up.
        rest_x: f32,
        rest_y: f32,
    }

    /// Starts controlling `device`: asks it for its screen. Its user is asked
    /// there unless they already allowed this PC.
    pub fn start(device: DeviceId) {
        let mut viewing = VIEWING.lock().unwrap_or_else(|e| e.into_inner());
        if viewing.as_ref().is_some_and(|v| v.device == device) {
            return;
        }
        // Whatever was up is let go first: one keyboard, one screen.
        if viewing.is_some() {
            drop(viewing);
            stop();
            viewing = VIEWING.lock().unwrap_or_else(|e| e.into_inner());
        }
        *viewing = Some(Viewing {
            device,
            left: false,
            right: false,
            middle: false,
            last_move: std::time::Instant::now(),
            rest_x: 0.0,
            rest_y: 0.0,
        });
        ACTIVE.store(true, Ordering::Relaxed);
        drop(viewing);

        // The screen, as a viewer asks for it: no phone-sized limits, and no
        // sound (a viewer hears its own PC, not the far one). `stay_awake` and
        // `screen_off` stay off: a PC left alone is the far user's business,
        // not the viewer's.
        let options = MirrorStart {
            max_size: 4096,
            fps: 60,
            bitrate: 20_000_000,
            audio: false,
            session: nectarlink_core::MIRROR_SCREEN,
            app: None,
            stay_awake: false,
            screen_off: false,
            watch: None,
            sound_only: false,
            display: None,
            app_user: None,
            window: None,
            no_prompt: false,
        };
        crate::core_host::spawn(async move {
            let Some(node) = crate::core_host::node() else { return };
            if let Err(e) = node.mirror_start(device, options).await {
                tracing::warn!(error = %e, "the other PC didn't share its screen");
                stop();
            }
        });
    }

    /// Stops controlling, letting go of every button first so none stays down
    /// on the far PC.
    pub fn stop() {
        let Some(viewing) = VIEWING.lock().unwrap_or_else(|e| e.into_inner()).take() else {
            ACTIVE.store(false, Ordering::Relaxed);
            return;
        };
        ACTIVE.store(false, Ordering::Relaxed);
        let device = viewing.device;
        for (held, button) in [
            (viewing.left, MouseButton::Left),
            (viewing.right, MouseButton::Right),
            (viewing.middle, MouseButton::Middle),
        ] {
            if held {
                send(device, MirrorInput::Button {
                    button,
                    action: ButtonAction::Up,
                    x: 0.5,
                    y: 0.5,
                });
            }
        }
        crate::core_host::spawn(async move {
            if let Some(node) = crate::core_host::node() {
                node.mirror_stop(device, nectarlink_core::MIRROR_SCREEN).await;
            }
        });
    }

    /// Whether this PC is controlling another one right now.
    pub fn is_active() -> bool {
        ACTIVE.load(Ordering::Relaxed)
    }

    /// The PC being controlled, if any.
    pub fn device() -> Option<DeviceId> {
        VIEWING.lock().unwrap_or_else(|e| e.into_inner()).as_ref().map(|v| v.device)
    }

    /// The pointer moved by `dx`, `dy` pixels as this PC's mouse reported it.
    pub fn pointer_moved(dx: f32, dy: f32) {
        if !dx.is_finite() || !dy.is_finite() {
            return;
        }
        let mut guard = VIEWING.lock().unwrap_or_else(|e| e.into_inner());
        let Some(viewing) = guard.as_mut() else { return };
        // Fast mice report many small movements: one message each would put
        // more on the link than the screen puts on it.
        if viewing.last_move.elapsed().as_millis() < u128::from(MOVE_INTERVAL_MS) {
            viewing.rest_x += dx * POINTER_SPEED / 100.0;
            viewing.rest_y += dy * POINTER_SPEED / 100.0;
            return;
        }
        let (dx, dy) = (
            viewing.rest_x + dx * POINTER_SPEED / 100.0,
            viewing.rest_y + dy * POINTER_SPEED / 100.0,
        );
        let (ix, iy) = (dx.round(), dy.round());
        viewing.rest_x = dx - ix;
        viewing.rest_y = dy - iy;
        viewing.last_move = std::time::Instant::now();
        let device = viewing.device;
        drop(guard);
        if ix != 0.0 || iy != 0.0 {
            send(device, MirrorInput::Move { dx: ix, dy: iy });
        }
    }

    /// A mouse button pressed or released on this PC, at `x`, `y` fractions of
    /// the picture the viewer shows.
    pub fn button(button: MouseButton, action: ButtonAction, x: f32, y: f32) {
        let mut guard = VIEWING.lock().unwrap_or_else(|e| e.into_inner());
        let Some(viewing) = guard.as_mut() else { return };
        let slot = match button {
            MouseButton::Left => &mut viewing.left,
            MouseButton::Right => &mut viewing.right,
            MouseButton::Middle => &mut viewing.middle,
        };
        *slot = matches!(action, ButtonAction::Down | ButtonAction::Click);
        let device = viewing.device;
        drop(guard);
        send(device, MirrorInput::Button { button, action, x, y });
    }

    /// The wheel at `x`, `y`, in notches (positive: down / right).
    pub fn scrolled(dx: f32, dy: f32, x: f32, y: f32) {
        let Some(device) = device() else { return };
        send(device, MirrorInput::Scroll { x, y, dx, dy });
    }

    /// A key went down or up on this PC. `name` is what the far PC calls it;
    /// `mods` are the modifiers held at that moment.
    pub fn key(name: &str, mods: &[KeyMod]) {
        if name.is_empty() {
            return;
        }
        let Some(device) = device() else { return };
        send(device, MirrorInput::Key { key: name.to_owned(), mods: mods.to_vec() });
    }

    /// Typed text, into whatever has the focus on the far PC.
    pub fn text(text: &str) {
        if text.is_empty() || text.len() > nectarlink_core::MIRROR_MAX_TEXT_BYTES {
            return;
        }
        let Some(device) = device() else { return };
        send(device, MirrorInput::Text { text: text.to_owned() });
    }

    /// Sends one input event, in order with the ones before it.
    fn send(device: DeviceId, input: MirrorInput) {
        crate::core_host::spawn(async move {
            let Some(node) = crate::core_host::node() else { return };
            if let Err(e) = node.mirror_input(device, nectarlink_core::MIRROR_SCREEN, input).await {
                tracing::debug!(error = %e, "input didn't reach the other PC");
            }
        });
    }
}

#[cfg(any(windows, target_os = "linux"))]
pub use imp::*;

#[cfg(not(any(windows, target_os = "linux")))]
mod imp {
    use nectarlink_core::{ButtonAction, DeviceId, KeyMod, MouseButton};

    pub fn start(_device: DeviceId) {}
    pub fn stop() {}
    pub fn is_active() -> bool {
        false
    }
    pub fn device() -> Option<DeviceId> {
        None
    }
    pub fn pointer_moved(_dx: f32, _dy: f32) {}
    pub fn button(_button: MouseButton, _action: ButtonAction, _x: f32, _y: f32) {}
    pub fn scrolled(_dx: f32, _dy: f32, _x: f32, _y: f32) {}
    pub fn key(_name: &str, _mods: &[KeyMod]) {}
    pub fn text(_text: &str) {}
}

#[cfg(not(any(windows, target_os = "linux")))]
pub use imp::*;
