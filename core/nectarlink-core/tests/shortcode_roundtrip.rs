// SPDX-License-Identifier: MPL-2.0
//! The round trip a short code is for: one side publishes, the other resolves,
//! over the real public relay.
//!
//! Ignored by default because it needs the network: `cargo test -p
//! nectarlink-core --test shortcode_roundtrip -- --ignored`.

use nectarlink_core::shortcode::{publish, resolve};
use nectarlink_protocol::pairing::PairingUri;
use nectarlink_protocol::shortcode::ShortCode;
use nectarlink_protocol::DeviceId;

fn a_uri() -> PairingUri {
    PairingUri {
        id: DeviceId([0x5a; 32]),
        secret: [0x11; 16],
        name: "roundtrip".into(),
        addrs: Vec::new(),
    }
}

/// A code no other run is likely to use, so a stale record cannot answer this.
fn a_fresh_code() -> ShortCode {
    let now = std::time::SystemTime::now()
        .duration_since(std::time::UNIX_EPOCH)
        .expect("clock after the epoch")
        .as_millis();
    let alphabet = "0123456789ABCDEFGHJKMNPQRSTVWXYZ";
    let bytes = alphabet.as_bytes();
    let mut text = String::with_capacity(6);
    let mut v = now;
    for _ in 0..6 {
        text.push(bytes[(v % 32) as usize] as char);
        v /= 32;
    }
    ShortCode::parse(&text).expect("six symbols from the alphabet")
}

#[tokio::test]
#[ignore = "needs the public pkarr relay"]
async fn a_code_published_here_resolves_there() {
    let code = a_fresh_code();
    let uri = a_uri();
    println!("code = {code}");

    publish(code, &uri).await.expect("publish to the public relay");
    println!("published");

    // The relay caches briefly; give it a moment before reading back.
    tokio::time::sleep(std::time::Duration::from_secs(2)).await;
    let got = resolve(code).await.expect("resolve from the public relay");
    assert_eq!(got, uri);
    println!("resolved: {got:?}");
}

#[tokio::test]
#[ignore = "needs the public pkarr relay"]
async fn a_code_nobody_published_is_not_found() {
    // A transport hiccup says nothing about whether a record exists, so retry
    // before reading the answer as "no such code".
    let code = a_fresh_code();
    let mut last = None;
    for _ in 0..3 {
        match resolve(code).await {
            Err(nectarlink_core::shortcode::ShortCodeError::NotFound) => return,
            Err(nectarlink_core::shortcode::ShortCodeError::Network(e)) => {
                last = Some(e);
                tokio::time::sleep(std::time::Duration::from_secs(2)).await;
            }
            other => panic!("expected NotFound, got {other:?}"),
        }
    }
    panic!("relay unreachable after 3 tries: {last:?}");
}