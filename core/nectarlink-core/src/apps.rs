// SPDX-License-Identifier: GPL-3.0-or-later
//! The apps service (`docs/protocol/apps.md`): a PC lists the apps it has
//! installed, and starts one when a paired device asks.

use std::sync::Arc;

pub use nectarlink_protocol::messages::{AppEntry, AppsEntries, AppsOpen, AppsOpened, apps};
use nectarlink_protocol::{Envelope, ErrorCode, messages::types};

use nectarlink_protocol::messages::apps as limits;

use crate::{Error, Result, node::Shared, session::{REQUEST_TIMEOUT, Session}};

/// Offered by PCs that share their installed apps.
pub const CAP_LIST: &str = "apps.list";
/// Offered by PCs that start an app when asked.
pub const CAP_OPEN: &str = "apps.open";

/// Handles incoming `apps.*` messages on the control stream. Returns whether
/// the message was one of ours.
pub(crate) async fn handle(
    shared: &Arc<Shared>,
    session: &Arc<Session>,
    env: &Envelope,
) -> Result<bool> {
    match env.t.as_str() {
        types::APPS_LIST => {
            if let Err((code, msg)) = check_served(shared, CAP_LIST) {
                session.send(Envelope::error(code, msg).reply_to(env.id)).await?;
                return Ok(true);
            }
            let platform = shared.platform.clone();
            let listed = tokio::task::spawn_blocking(move || platform.apps_list())
                .await
                .unwrap_or_else(|e| Err(crate::Error::Protocol(e.to_string())));
            let reply = match listed {
                Ok(raw) => {
                    let mut entries: Vec<AppEntry> =
                        raw.into_iter().filter_map(AppEntry::sanitized).collect();
                    entries.truncate(limits::MAX_ENTRIES);
                    entries.sort_by(|a, b| a.name.to_lowercase().cmp(&b.name.to_lowercase()));
                    Envelope::new(types::APPS_ENTRIES, &AppsEntries { entries })
                        .map(|e| e.reply_to(env.id))
                }
                Err(e) => Ok(Envelope::error(ErrorCode::Internal, e.to_string()).reply_to(env.id)),
            };
            session.send(reply?).await?;
            Ok(true)
        }
        types::APPS_OPEN => {
            if let Err((code, msg)) = check_served(shared, CAP_OPEN) {
                session.send(Envelope::error(code, msg).reply_to(env.id)).await?;
                return Ok(true);
            }
            let req = match env.body::<AppsOpen>() {
                Ok(r) if r.is_valid() => r,
                _ => {
                    let reply = Envelope::error(ErrorCode::BadMessage, "invalid apps.open")
                        .reply_to(env.id);
                    session.send(reply).await?;
                    return Ok(true);
                }
            };
            let platform = shared.platform.clone();
            let outcome = tokio::task::spawn_blocking(move || platform.apps_open(&req.target))
                .await
                .unwrap_or_else(|e| Err(crate::Error::Protocol(e.to_string())));
            // A refusal is an error, not an "opened: false": a target this PC
            // never listed is denied, and the caller has to see that rather
            // than a plain no.
            match outcome {
                Ok(opened) => {
                    let body = AppsOpened { opened };
                    session.send(Envelope::new(types::APPS_OPENED, &body)?.reply_to(env.id)).await?;
                }
                Err(e) => {
                    let (code, msg) = match e {
                        crate::Error::Denied => (ErrorCode::Denied, "that app is not on this PC".to_owned()),
                        crate::Error::Unsupported => {
                            (ErrorCode::Unsupported, "this PC does not open apps".to_owned())
                        }
                        other => (ErrorCode::Internal, other.to_string()),
                    };
                    session.send(Envelope::error(code, msg).reply_to(env.id)).await?;
                }
            }
            Ok(true)
        }
        _ => Ok(false),
    }
}

/// Whether this device offers `cap` and the app setting allows it at all.
fn check_served(shared: &Arc<Shared>, cap: &str) -> std::result::Result<(), (ErrorCode, String)> {
    if !shared.we_offer(cap) {
        return Err((ErrorCode::Unsupported, format!("{cap} is not offered by this device")));
    }
    Ok(())
}

/// Lists the apps a connected PC has installed (`apps.list`).
pub(crate) async fn list(shared: &Arc<Shared>, session: &Arc<Session>) -> Result<Vec<AppEntry>> {
    if !peer_offers(shared, session, CAP_LIST)? {
        return Err(Error::Unsupported);
    }
    let req = Envelope::new(types::APPS_LIST, &Empty {})?;
    let reply = session.request(req, REQUEST_TIMEOUT).await?;
    let body: AppsEntries = reply.expect_body(types::APPS_ENTRIES)?;
    Ok(body.entries.into_iter().filter_map(AppEntry::sanitized).collect())
}

/// Starts an app on a connected PC (`apps.open`).
pub(crate) async fn open(
    shared: &Arc<Shared>,
    session: &Arc<Session>,
    target: String,
) -> Result<bool> {
    if !peer_offers(shared, session, CAP_OPEN)? {
        return Err(Error::Unsupported);
    }
    let body = AppsOpen { target, args: None };
    if !body.is_valid() {
        return Err(Error::Protocol("invalid apps.open target".into()));
    }
    let req = Envelope::new(types::APPS_OPEN, &body)?;
    let reply = session.request(req, REQUEST_TIMEOUT).await?;
    let opened: AppsOpened = reply.expect_body(types::APPS_OPENED)?;
    Ok(opened.opened)
}

fn peer_offers(shared: &Shared, session: &Arc<Session>, cap: &str) -> Result<bool> {
    shared.store.peer_has_cap(&session.peer, cap)
}

#[derive(serde::Serialize)]
struct Empty {}
