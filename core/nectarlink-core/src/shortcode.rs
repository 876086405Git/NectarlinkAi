// SPDX-License-Identifier: MPL-2.0
//! Short pairing codes over the public pkarr DNS, so two devices can find each
//! other from six symbols without a server of our own.
//!
//! # The exchange
//!
//! ```text
//! host:  code -> seed -> Ed25519 key -> sign a TXT record -> PUT dns.iroh.link/pkarr/<key>
//! guest: code -> seed -> the same key -> GET dns.iroh.link/pkarr/<key> -> verify -> read link
//! ```
//!
//! The record holds the pairing link *sealed* with a key derived from the code,
//! so the relay (and anyone reading the DNS) sees ciphertext. Only someone with
//! the code can open it — and even they still have to pass the 6-digit check the
//! ceremony ends with, which is what keeps a guessed code from pairing.
//!
//! # Why a derived key and not the device key
//!
//! A record must be signed by the key it is published under, and this device
//! cannot sign with a key derived from a code it just invented — it *can*, since
//! the seed is in hand, and that is the point: the code is the only input, so
//! both sides compute the same key without either of them being special.
//!
//! # What this costs
//!
//! Nothing. `dns.iroh.link` is number 0's public pkarr relay, the same one the
//! app already publishes its own addresses to. No account, no domain, no server.

use std::time::Duration;

use iroh_dns::pkarr::SignedPacket;
use nectarlink_protocol::pairing::PairingUri;
use nectarlink_protocol::shortcode::ShortCode;
use ring::aead::{AES_256_GCM, Aad, LessSafeKey, Nonce, UnboundKey};
use ring::rand::{SecureRandom, SystemRandom};

/// Where records live. The same relay the app already publishes its own
/// addresses to, so a fresh install can reach this without any setup.
const PKARR_RELAY: &str = "https://dns.iroh.link/pkarr";
/// The TXT name inside the record. Fixed: the key it is published under already
/// namespaces it.
const RECORD_NAME: &str = "_nectarlink";
/// How long a published code stays resolvable. Short: a code is meant to be
/// used now, and a long window is only a longer time to guess it.
const RECORD_TTL: u32 = 300;

/// How long a published code stays resolvable, in seconds. A code is meant to
/// be used now, and a longer window is only a longer time to guess it.
pub const TTL_SECONDS: u32 = RECORD_TTL;
/// A resolve that takes longer than this is treated as "no such code".
const NET_TIMEOUT: Duration = Duration::from_secs(8);
/// Nonce length for AES-256-GCM.
const NONCE_LEN: usize = 12;

#[derive(Debug, thiserror::Error)]
pub enum ShortCodeError {
    #[error("can't reach the relay: {0}")]
    Network(String),
    #[error("the relay refused the record: HTTP {0}")]
    Refused(u16),
    #[error("no device is offering that code")]
    NotFound,
    #[error("that code's record is damaged")]
    Damaged,
    #[error("that code's record is not a Weavela link")]
    NotALink,
}

/// Publishes `uri` under `code`, so a device that types the code can fetch it.
///
/// Publishing again with the same code replaces the previous record: a code is
/// a slot, not a queue.
pub async fn publish(code: ShortCode, uri: &PairingUri) -> Result<(), ShortCodeError> {
    let seed = code.seed();
    let key = iroh::SecretKey::from_bytes(&seed);
    // A DNS TXT string holds 255 bytes, and a sealed, base64 link with its
    // LAN addresses runs past that. The addresses are the part to drop: a
    // code is for two devices on different networks, where the relay and the
    // published DNS record are how they find each other anyway. On one
    // network the nearby flow already pairs without any of this.
    let trimmed = PairingUri {
        id: uri.id,
        secret: uri.secret,
        name: uri.name.clone(),
        addrs: Vec::new(),
    };
    let payload = seal(&seed, trimmed.to_uri().as_bytes())?;
    let payload = encode_text(&payload);
    let packet = SignedPacket::from_txt_strings(&key, RECORD_NAME, [payload], RECORD_TTL)
        .map_err(|e| ShortCodeError::Network(e.to_string()))?;

    let url = format!("{PKARR_RELAY}/{}", key.public().to_z32());
    let client = http_client()?;
    let response = tokio::time::timeout(
        NET_TIMEOUT,
        client
            .put(&url)
            .header("content-type", "application/octet-stream")
            .body(packet.to_relay_payload())
            .send(),
    )
    .await
    .map_err(|_| ShortCodeError::Network("timed out".into()))?
    .map_err(|e| ShortCodeError::Network(e.to_string()))?;

    if !response.status().is_success() {
        return Err(ShortCodeError::Refused(response.status().as_u16()));
    }
    Ok(())
}

/// Finds the link published under `code`.
pub async fn resolve(code: ShortCode) -> Result<PairingUri, ShortCodeError> {
    let seed = code.seed();
    let key = iroh::SecretKey::from_bytes(&seed);
    let url = format!("{PKARR_RELAY}/{}", key.public().to_z32());
    let client = http_client()?;
    let response = tokio::time::timeout(NET_TIMEOUT, client.get(&url).send())
        .await
        .map_err(|_| ShortCodeError::Network("timed out".into()))?
        .map_err(|e| ShortCodeError::Network(e.to_string()))?;

    if response.status().as_u16() == 404 {
        return Err(ShortCodeError::NotFound);
    }
    if !response.status().is_success() {
        return Err(ShortCodeError::Refused(response.status().as_u16()));
    }
    let body = response
        .bytes()
        .await
        .map_err(|e| ShortCodeError::Network(e.to_string()))?;
    if body.is_empty() {
        return Err(ShortCodeError::NotFound);
    }

    let packet = SignedPacket::from_relay_payload(&key.public(), &body)
        .map_err(|_| ShortCodeError::Damaged)?;
    let sealed = packet
        .txt_records(RECORD_NAME)
        .into_iter()
        .next()
        .ok_or(ShortCodeError::NotFound)?;
    let sealed = decode_text(&sealed).ok_or(ShortCodeError::Damaged)?;
    let plain = open(&seed, &sealed)?;
    let text = String::from_utf8(plain).map_err(|_| ShortCodeError::Damaged)?;
    PairingUri::parse(&text).map_err(|_| ShortCodeError::NotALink)
}

/// A TXT record carries text of at most 255 bytes, so the sealed bytes travel as
/// base64: hex would double a 170-byte link past that limit, and a raw link is
/// not text a TXT record can hold at all.
fn encode_text(bytes: &[u8]) -> String {
    use data_encoding::BASE64URL_NOPAD;
    BASE64URL_NOPAD.encode(bytes)
}

fn decode_text(text: &str) -> Option<Vec<u8>> {
    use data_encoding::BASE64URL_NOPAD;
    BASE64URL_NOPAD.decode(text.trim().as_bytes()).ok()
}

/// A client with the same TLS stack the rest of the app uses.
fn http_client() -> Result<reqwest::Client, ShortCodeError> {
    reqwest::Client::builder()
        .timeout(NET_TIMEOUT)
        .build()
        .map_err(|e| ShortCodeError::Network(e.to_string()))
}

/// Encrypts the link with a key derived from the code, prefixed by its nonce.
fn seal(seed: &[u8; 32], plain: &[u8]) -> Result<Vec<u8>, ShortCodeError> {
    let key = aead_key(seed)?;
    let mut nonce_bytes = [0u8; NONCE_LEN];
    SystemRandom::new()
        .fill(&mut nonce_bytes)
        .map_err(|_| ShortCodeError::Damaged)?;
    let mut body = plain.to_vec();
    key.seal_in_place_append_tag(
        Nonce::assume_unique_for_key(nonce_bytes),
        Aad::empty(),
        &mut body,
    )
    .map_err(|_| ShortCodeError::Damaged)?;
    let mut out = Vec::with_capacity(NONCE_LEN + body.len());
    out.extend_from_slice(&nonce_bytes);
    out.extend_from_slice(&body);
    Ok(out)
}

/// The inverse of [`seal`]. A wrong code lands here as `Damaged`, which is the
/// same answer as a corrupted record: neither can be told apart, and neither
/// should be.
fn open(seed: &[u8; 32], sealed: &[u8]) -> Result<Vec<u8>, ShortCodeError> {
    if sealed.len() <= NONCE_LEN {
        return Err(ShortCodeError::Damaged);
    }
    let (nonce_bytes, body) = sealed.split_at(NONCE_LEN);
    let nonce: [u8; NONCE_LEN] = nonce_bytes.try_into().map_err(|_| ShortCodeError::Damaged)?;
    let key = aead_key(seed)?;
    let mut buf = body.to_vec();
    let plain = key
        .open_in_place(Nonce::assume_unique_for_key(nonce), Aad::empty(), &mut buf)
        .map_err(|_| ShortCodeError::Damaged)?;
    Ok(plain.to_vec())
}

/// AES-256-GCM under a key of its own, derived from the same seed with a
/// different label so the signing key and the sealing key are never the same.
fn aead_key(seed: &[u8; 32]) -> Result<LessSafeKey, ShortCodeError> {
    use hmac::{Hmac, KeyInit, Mac};
    use sha2::Sha256;
    let mut mac =
        <Hmac<Sha256> as KeyInit>::new_from_slice(seed).map_err(|_| ShortCodeError::Damaged)?;
    mac.update(b"nectarlink-short-code-seal-v0");
    let derived = mac.finalize().into_bytes();
    let key = UnboundKey::new(&AES_256_GCM, &derived).map_err(|_| ShortCodeError::Damaged)?;
    Ok(LessSafeKey::new(key))
}

#[cfg(test)]
mod tests {
    use super::*;
    use nectarlink_protocol::DeviceId;

    fn a_uri() -> PairingUri {
        PairingUri {
            id: DeviceId([7u8; 32]),
            secret: [9u8; 16],
            name: "desk".into(),
            addrs: Vec::new(),
        }
    }

    #[test]
    fn a_sealed_link_opens_with_the_same_code() {
        let code = ShortCode::parse("K7M2QX").unwrap();
        let seed = code.seed();
        let sealed = seal(&seed, a_uri().to_uri().as_bytes()).unwrap();
        let plain = open(&seed, &sealed).unwrap();
        let got = PairingUri::parse(&String::from_utf8(plain).unwrap()).unwrap();
        assert_eq!(got, a_uri());
    }

    #[test]
    fn another_code_cannot_open_it() {
        let sealed = seal(&ShortCode::parse("K7M2QX").unwrap().seed(), b"secret").unwrap();
        let other = ShortCode::parse("K7M2QY").unwrap().seed();
        assert!(matches!(open(&other, &sealed), Err(ShortCodeError::Damaged)));
    }

    #[test]
    fn the_record_does_not_contain_the_link() {
        // What the relay stores must not read as a link: that is the whole point
        // of sealing it.
        let uri = a_uri();
        let sealed = seal(&ShortCode::parse("K7M2QX").unwrap().seed(), uri.to_uri().as_bytes()).unwrap();
        let haystack = String::from_utf8_lossy(&sealed);
        assert!(!haystack.contains("nectarlink://pair"), "the sealed record leaked the link");
        assert!(!haystack.contains(&uri.id.to_string()), "the sealed record leaked the device id");
    }

    #[test]
    fn a_sealed_link_fits_in_a_txt_record() {
        // A DNS TXT string holds at most 255 bytes, and a link that does not fit
        // fails at publish time with "DNS encoding error" — after the pairing
        // screen is already up. Keep the worst realistic case under the limit.
        let uri = PairingUri {
            id: DeviceId([0xff; 32]),
            secret: [0xff; 16],
            name: "a-rather-long-computer-name".into(),
            addrs: Vec::new(),
        };
        let seed = ShortCode::parse("K7M2QX").unwrap().seed();
        let sealed = seal(&seed, uri.to_uri().as_bytes()).unwrap();
        let encoded = encode_text(&sealed);
        assert!(
            encoded.len() <= 255,
            "the sealed link is {} bytes, past the 255-byte TXT limit",
            encoded.len()
        );
    }

    #[test]
    fn a_truncated_record_is_refused() {
        let seed = ShortCode::parse("K7M2QX").unwrap().seed();
        assert!(matches!(open(&seed, &[]), Err(ShortCodeError::Damaged)));
        assert!(matches!(open(&seed, &[1, 2, 3]), Err(ShortCodeError::Damaged)));
    }

    #[test]
    fn two_publications_of_one_code_differ_but_both_open() {
        // A fresh nonce per publication, so the relay never sees the same bytes
        // twice, and both still open with the code.
        let seed = ShortCode::parse("K7M2QX").unwrap().seed();
        let a = seal(&seed, b"same").unwrap();
        let b = seal(&seed, b"same").unwrap();
        assert_ne!(a, b, "each publication needs its own nonce");
        assert_eq!(open(&seed, &a).unwrap(), b"same");
        assert_eq!(open(&seed, &b).unwrap(), b"same");
    }
}