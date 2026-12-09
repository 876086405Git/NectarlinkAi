// SPDX-License-Identifier: GPL-3.0-or-later
//! `Pairing`: drives the pairing screen. Shows a QR code that refreshes
//! itself until a phone pairs, lists nearby devices for code pairing, and
//! handles the 6-digit code check.

use std::{
    pin::Pin,
    time::{Duration, SystemTime, UNIX_EPOCH},
};

use std::sync::Mutex;

use cxx_qt::{CxxQtType, Threading};
use cxx_qt_lib::{QHash, QHashPair_QString_QVariant, QList, QString, QVariant};
use nectarlink_core::{DeviceId, PairingFailure};

use crate::{
    core_host, qr,
    state::{Changes, PairingView},
};

/// Matches the core's pairing window (PAIRING_TTL).
const QR_LIFETIME: Duration = Duration::from_secs(5 * 60);

#[cxx_qt::bridge]
pub mod qobject {
    unsafe extern "C++" {
        include!("cxx-qt-lib/qstring.h");
        type QString = cxx_qt_lib::QString;
        include!("cxx-qt-lib/qlist.h");
        type QList_QVariant = cxx_qt_lib::QList<cxx_qt_lib::QVariant>;
    }

    #[auto_cxx_name]
    unsafe extern "RustQt" {
        #[qobject]
        #[qml_element]
        #[qml_singleton]
        /// "idle", "starting", "hosting", "connecting", "comparing",
        /// "confirmed", "paired" or "failed".
        #[qproperty(QString, state)]
        /// The six-symbol code standing for this PC's pairing link, or empty.
        #[qproperty(QString, short_code)]
        /// The pairing link as text, for sending to a PC that cannot scan it.
        #[qproperty(QString, link)]
        /// The QR code as an SVG path over a `qrSize`×`qrSize` grid.
        #[qproperty(QString, qr_path)]
        #[qproperty(i32, qr_size)]
        /// When the QR code expires (ms since the epoch); it refreshes itself.
        #[qproperty(f64, expires_at)]
        /// The 6-digit code to compare, and the device it's shared with.
        #[qproperty(QString, code)]
        #[qproperty(QString, peer_name)]
        /// Why pairing failed: "rejected", "declined", "expired",
        /// "unreachable" or "other".
        #[qproperty(QString, failure)]
        /// Devices nearby in pairing mode: `[{ id, name }]`.
        #[qproperty(QList_QVariant, nearby)]
        type Pairing = super::PairingRust;

        /// Shows a QR code (and accepts nearby pairing) until cancelled.
        #[qinvokable]
        fn start(self: Pin<&mut Pairing>);
        /// Makes a pairing link without a pairing screen: the PCs page shows
        /// it to copy, and this PC accepts the other one while it lasts.
        /// Returns nothing; the link arrives as \`link\`.
        #[qinvokable]
        #[cxx_name = "beginLink"]
        fn begin_link(self: Pin<&mut Pairing>);
        /// Stops accepting a pairing link made by \`beginLink\`.
        #[qinvokable]
        #[cxx_name = "endLink"]
        fn end_link(self: Pin<&mut Pairing>);
        /// Pairs with a nearby device that shows its pairing screen.
        #[qinvokable]
        fn pair_nearby(self: Pin<&mut Pairing>, device: &QString);
        /// Makes a six-symbol code standing for a pairing link, so the other
        /// device can pair by typing it. Returns nothing; the code arrives as
        /// \`shortCode\`.
        #[qinvokable]
        #[cxx_name = "startShortCode"]
        fn start_short_code(self: Pin<&mut Pairing>);
        /// Pairs with the device offering \`code\`.
        #[qinvokable]
        #[cxx_name = "joinShortCode"]
        fn join_short_code(self: Pin<&mut Pairing>, code: &QString);
        /// Joins a PC whose pairing link was pasted here rather than scanned.
        /// The link carries the secret and the addresses to try, so this works
        /// across networks where nothing announces itself. Says what went
        /// wrong as \`failure\` does for a scan.
        #[qinvokable]
        #[cxx_name = "pairWithLink"]
        fn pair_with_link(self: Pin<&mut Pairing>, link: &QString);
        /// Answers the code comparison.
        #[qinvokable]
        fn confirm(self: Pin<&mut Pairing>, codes_match: bool);
        /// Leaves pairing mode.
        #[qinvokable]
        fn cancel(self: Pin<&mut Pairing>);
        /// Whether a pairing screen (with its list of nearby phones) is on
        /// screen: this PC then asks the LAN who's there often.
        #[qinvokable]
        #[cxx_name = "setNearbyShown"]
        fn set_nearby_shown(self: &Pairing, shown: bool);
    }

    impl cxx_qt::Threading for Pairing {}
    impl cxx_qt::Initialize for Pairing {}
}

#[derive(Default)]
pub struct PairingRust {
    state: QString,
    short_code: QString,
    link: QString,
    qr_path: QString,
    qr_size: i32,
    expires_at: f64,
    code: QString,
    peer_name: QString,
    failure: QString,
    nearby: QList<QVariant>,
    /// The link currently shown, to re-encode only when it changes.
    shown_uri: String,
}

impl cxx_qt::Initialize for qobject::Pairing {
    fn initialize(mut self: Pin<&mut Self>) {
        self.as_mut().set_state(QString::from("idle"));
        super::subscribe(
            self.qt_thread(),
            Changes::PAIRING | Changes::DISCOVERED | Changes::DEVICES,
            Self::refresh,
        );
    }
}

/// A short code made by `start_short_code`, waiting for `refresh` to put it
/// on screen. The spawn that makes it cannot reach the object it belongs to.
static PENDING_CODE: Mutex<Option<String>> = Mutex::new(None);

fn hub() -> &'static crate::state::Hub {
    &core_host::host().hub
}

/// Asks the core for a fresh pairing link and shows it.
fn host_qr() {
    let mut skip = false;
    hub().update(|s| {
        if matches!(
            s.pairing,
            PairingView::Comparing { .. } | PairingView::Confirmed { .. } | PairingView::Connecting { .. }
        ) {
            skip = true;
            Changes::NONE
        } else {
            s.set_pairing(PairingView::Starting)
        }
    });
    if skip {
        return;
    }
    let Some(node) = core_host::node() else {
        hub().update(|s| s.set_pairing(PairingView::Failed(PairingFailure::Other("not ready".into()))));
        return;
    };
    core_host::spawn(async move {
        let next = match node.pairing_start_qr().await {
            Ok(uri) => {
                PairingView::Hosting { uri: uri.to_uri(), expires_at: SystemTime::now() + QR_LIFETIME }
            }
            Err(e) => {
                tracing::warn!(error = %e, "can't start pairing");
                PairingView::Failed(PairingFailure::Other(e.to_string()))
            }
        };
        // Don't resurrect a screen the user already left, or clobber a SAS code check.
        hub()
            .update(|s| if s.pairing == PairingView::Starting { s.set_pairing(next) } else { Changes::NONE });
    });
}

impl qobject::Pairing {
    fn refresh(mut self: Pin<&mut Self>) {
        let (view, nearby, names) = hub().read(|s| {
            let peer = match &s.pairing {
                PairingView::Connecting { peer }
                | PairingView::Comparing { peer, .. }
                | PairingView::Confirmed { peer, .. } => Some(*peer),
                _ => None,
            };
            let nearby: Vec<(DeviceId, String)> =
                s.discovered.iter().map(|d| (d.id, d.name.clone().unwrap_or_else(|| d.id.short()))).collect();
            (s.pairing.clone(), nearby, peer.and_then(|p| s.name_of(&p)))
        });

        // An expired QR code is replaced right away; the user never sees
        // "expired" while the pairing screen is open.
        if view == PairingView::Failed(PairingFailure::Expired) && self.state == QString::from("hosting") {
            host_qr();
            return;
        }

        // A code made by start_short_code reaches the screen here.
        if matches!(&view, PairingView::Hosting { .. }) {
            if let Some(code) = PENDING_CODE.lock().expect("code slot").take() {
                self.as_mut().set_short_code(QString::from(&code));
            }
        }
        if !matches!(&view, PairingView::Hosting { .. }) {
            if !self.link.is_empty() {
                self.as_mut().set_link(QString::default());
            }
            if !self.short_code.is_empty() {
                self.as_mut().set_short_code(QString::default());
            }
        }
        let state = match &view {
            PairingView::Idle => "idle",
            PairingView::Starting => "starting",
            PairingView::Hosting { .. } => "hosting",
            PairingView::Connecting { .. } => "connecting",
            PairingView::Comparing { .. } => "comparing",
            PairingView::Confirmed { .. } => "confirmed",
            PairingView::Paired { .. } => "paired",
            PairingView::Failed(_) => "failed",
        };
        match &view {
            PairingView::Hosting { uri, expires_at } => {
                if self.shown_uri != *uri {
                    match qr::encode(uri) {
                        Ok(code) => {
                            self.as_mut().set_qr_path(QString::from(&code.path));
                            self.as_mut().set_qr_size(code.size as i32);
                        }
                        Err(e) => tracing::error!(error = %e, "can't encode the pairing link"),
                    }
                    self.as_mut().rust_mut().shown_uri = uri.clone();
                }
                let ms = expires_at.duration_since(UNIX_EPOCH).unwrap_or_default().as_millis() as f64;
                if self.link != QString::from(uri) {
                    self.as_mut().set_link(QString::from(uri));
                }
                self.as_mut().set_expires_at(ms);
            }
            PairingView::Comparing { code, .. } | PairingView::Confirmed { code, .. } => {
                self.as_mut().set_code(QString::from(code));
            }
            PairingView::Paired { name, .. } => self.as_mut().set_peer_name(QString::from(name)),
            PairingView::Failed(failure) => {
                let failure = match failure {
                    PairingFailure::Rejected => "rejected",
                    PairingFailure::Declined => "declined",
                    PairingFailure::Expired => "expired",
                    PairingFailure::Unreachable => "unreachable",
                    PairingFailure::NotPairing => "not_pairing",
                    PairingFailure::Other(_) => "other",
                };
                self.as_mut().set_failure(QString::from(failure));
            }
            _ => {}
        }
        if let Some(name) = names {
            self.as_mut().set_peer_name(QString::from(&name));
        }

        let mut list = QList::<QVariant>::default();
        for (id, name) in nearby {
            let mut item = QHash::<QHashPair_QString_QVariant>::default();
            item.insert(QString::from("id"), QVariant::from(&QString::from(&id.to_string())));
            item.insert(QString::from("name"), QVariant::from(&QString::from(&name)));
            list.append(QVariant::from(&item));
        }
        self.as_mut().set_nearby(list);
        // Last, so QML reacting to the state sees the details already set.
        self.as_mut().set_state(QString::from(state));
    }

    pub fn start(self: Pin<&mut Self>) {
        host_qr();
    }

    pub fn begin_link(self: Pin<&mut Self>) {
        host_qr();
    }

    pub fn end_link(self: Pin<&mut Self>) {
        if let Some(node) = core_host::node() {
            node.pairing_cancel();
        }
        hub().update(|s| s.set_pairing(PairingView::Idle));
    }

    pub fn pair_nearby(self: Pin<&mut Self>, device: &QString) {
        let (Some(peer), Some(node)) = (super::parse_device(device), core_host::node()) else { return };
        hub().update(|s| s.set_pairing(PairingView::Connecting { peer }));
        core_host::spawn(async move {
            // Success and failure arrive as pairing events.
            if let Err(e) = node.pairing_start_nearby(peer).await {
                tracing::info!(error = %e, "nearby pairing ended");
                hub().update(|s| match s.pairing {
                    PairingView::Connecting { .. } => {
                        s.set_pairing(PairingView::Failed(PairingFailure::Unreachable))
                    }
                    _ => Changes::NONE,
                });
            }
        });
    }

    pub fn start_short_code(self: Pin<&mut Self>) {
        let Some(node) = core_host::node() else { return };
        hub().update(|s| s.set_pairing(PairingView::Starting));
        core_host::spawn(async move {
            match node.pairing_start_short().await {
                Ok((code, uri)) => {
                    let code = code.to_display();
                    let uri = uri.to_uri();
                    hub().update(|s| {
                        s.set_pairing(PairingView::Hosting {
                            uri,
                            expires_at: SystemTime::now() + QR_LIFETIME,
                        })
                    });
                    // Handed to refresh() through a slot of its own: the code
                    // belongs to this pairing, and the object that shows it is
                    // refreshed from the hub on a timer.
                    PENDING_CODE.lock().expect("code slot").replace(code);
                }
                Err(e) => {
                    tracing::warn!(error = %e, "can't publish a pairing code");
                    hub().update(|s| {
                        s.set_pairing(PairingView::Failed(PairingFailure::Other(e.to_string())))
                    });
                }
            }
        });
    }

    pub fn join_short_code(self: Pin<&mut Self>, code: &QString) {
        let Ok(code) = nectarlink_protocol::shortcode::ShortCode::parse(&String::from(code)) else {
            hub().update(|s| {
                s.set_pairing(PairingView::Failed(PairingFailure::Other(
                    "that isn't a pairing code".into(),
                )))
            });
            return;
        };
        let Some(node) = core_host::node() else { return };
        hub().update(|s| s.set_pairing(PairingView::Connecting { peer: node.device_id() }));
        core_host::spawn(async move {
            // Success and failure arrive as pairing events.
            if let Err(e) = node.pairing_join_short(code).await {
                tracing::info!(error = %e, "pairing with a short code ended");
                hub().update(|s| match s.pairing {
                    PairingView::Connecting { .. } => {
                        s.set_pairing(PairingView::Failed(PairingFailure::Unreachable))
                    }
                    _ => Changes::NONE,
                });
            }
        });
    }

    pub fn pair_with_link(self: Pin<&mut Self>, link: &QString) {
        let link = String::from(link).trim().to_owned();
        if link.is_empty() {
            return;
        }
        let Some(node) = core_host::node() else { return };
        // The peer's ID is in the link; until the ceremony answers, show it as
        // connecting so the page can say something is happening.
        let peer = nectarlink_core::PairingUri::parse(&link).ok().map(|uri| uri.id);
        if let Some(peer) = peer {
            hub().update(|s| s.set_pairing(PairingView::Connecting { peer }));
        }
        core_host::spawn(async move {
            // Success and failure arrive as pairing events.
            if let Err(e) = node.pairing_join(&link).await {
                tracing::info!(error = %e, "pairing with a pasted link ended");
                hub().update(|s| match s.pairing {
                    PairingView::Connecting { .. } => {
                        s.set_pairing(PairingView::Failed(PairingFailure::Unreachable))
                    }
                    _ => Changes::NONE,
                });
            }
        });
    }

    pub fn confirm(self: Pin<&mut Self>, codes_match: bool) {
        let Some(node) = core_host::node() else { return };
        let comparing = hub().read(|s| match &s.pairing {
            PairingView::Comparing { peer, code } => Some((*peer, code.clone())),
            _ => None,
        });
        let Some((peer, code)) = comparing else { return };
        if let Err(e) = node.pairing_confirm(codes_match) {
            tracing::warn!(error = %e, "can't answer the code check");
        }
        let next = if codes_match {
            PairingView::Confirmed { peer, code }
        } else {
            PairingView::Failed(PairingFailure::Declined)
        };
        hub().update(|s| s.set_pairing(next));
    }

    pub fn set_nearby_shown(&self, shown: bool) {
        if let Some(node) = core_host::node() {
            node.set_discovery_fast(shown);
        }
    }

    pub fn cancel(self: Pin<&mut Self>) {
        if let Some(node) = core_host::node() {
            node.pairing_cancel();
        }
        hub().update(|s| s.set_pairing(PairingView::Idle));
    }
}
