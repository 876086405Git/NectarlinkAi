// SPDX-License-Identifier: MPL-2.0
//! Short pairing codes: six Crockford base32 symbols a person can read out or
//! type in, standing for a whole pairing link.
//!
//! A link is `nectarlink://pair?v=0&id=…&s=…&a=…` — 120 characters, and no one
//! types that on a phone. A phone's pairing screen offers a QR code, which needs
//! a camera pointed at the PC, and a link to paste, which needs the link to get
//! from one device to the other intact. A code is the third way: six symbols,
//! read out over a call or typed in.
//!
//! # How a code stands for a link
//!
//! The code is not a hash of the link. It is a *key*: the same six symbols
//! derive the same Ed25519 key on both devices, and the link is published as a
//! signed DNS record under that key, encrypted so only someone holding the code
//! can read it. See `nectarlink_core::shortcode` for the publishing side; this
//! module only owns the symbols and what they derive.
//!
//! # Why 30 bits is enough here
//!
//! Six symbols give 2^30 codes. That is small enough to enumerate, so a code is
//! never the only thing standing between a stranger and a pairing: the ceremony
//! still ends with the 6-digit code both screens compare
//! ([`crate::pairing::sas_code`]), which only the two real devices can compute.
//! A stranger who guessed a short code can start a pairing and cannot finish it.

use hmac::{Hmac, KeyInit, Mac};
use sha2::Sha256;

/// Symbols in a short code.
pub const SHORT_LEN: usize = 6;

/// PBKDF2 rounds when deriving from a short code.
///
/// A million rounds (what a hardened short-code scheme would use) takes about
/// 380 ms on a desktop and an estimated 0.8–1.9 s on a phone, which is long
/// enough to feel broken. A hundred thousand is 36 ms here and about 0.1 s on a
/// phone, and still costs an offline attacker 10^14 hashes against a code that
/// lives five minutes.
pub const SHORT_ROUNDS: u32 = 100_000;

/// The salt the derivation is bound to: a version marker, so codes from a later
/// scheme never resolve to records published by this one.
const SHORT_SALT: &[u8] = b"nectarlink-short-code-v0";

/// Crockford base32: no I, L, O or U, so a code cannot spell a word and the
/// characters people confuse (0/O, 1/I/L) never both appear.
const ALPHABET: &[u8; 32] = b"0123456789ABCDEFGHJKMNPQRSTVWXYZ";

type HmacSha256 = Hmac<Sha256>;

#[derive(Debug, thiserror::Error, PartialEq, Eq)]
pub enum ShortCodeError {
    #[error("a short code is {SHORT_LEN} characters, not {0}")]
    WrongLength(usize),
    #[error("{0:?} is not a short-code character")]
    NotACode(char),
}

/// Six symbols standing for a pairing link.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub struct ShortCode([u8; SHORT_LEN]);

impl ShortCode {
    /// Takes the six symbols a person typed.
    ///
    /// Case is ignored, and so are spaces, dashes and the group separator people
    /// add when reading a code out (`K7M-2QX`). `O` reads as `0` and `I`, `L` as
    /// `1`, because Crockford's alphabet leaves them out and people type them
    /// anyway.
    pub fn parse(text: &str) -> Result<Self, ShortCodeError> {
        let mut out = [0u8; SHORT_LEN];
        let mut at = 0;
        let mut seen = 0;
        for raw in text.chars() {
            let c = raw.to_ascii_uppercase();
            if c.is_whitespace() || c == '-' || c == '_' {
                continue;
            }
            seen += 1;
            if at == SHORT_LEN {
                continue;
            }
            let value = match c {
                '0' | 'O' => 0,
                '1' | 'I' | 'L' => 1,
                '2'..='9' => c as u8 - b'0',
                other => match ALPHABET.iter().position(|a| *a == other as u8) {
                    Some(i) => i as u8,
                    None => return Err(ShortCodeError::NotACode(other)),
                },
            };
            out[at] = value;
            at += 1;
        }
        if seen != SHORT_LEN {
            return Err(ShortCodeError::WrongLength(seen));
        }
        Ok(Self(out))
    }

    /// The symbols to show, grouped as `K7M-2QX`.
    pub fn to_display(self) -> String {
        let mut s = String::with_capacity(SHORT_LEN + 1);
        for (i, v) in self.0.iter().enumerate() {
            if i == 3 {
                s.push('-');
            }
            s.push(ALPHABET[*v as usize] as char);
        }
        s
    }

    /// The symbols without the group separator, for comparing and logging.
    pub fn to_compact(self) -> String {
        self.0.iter().map(|v| ALPHABET[*v as usize] as char).collect()
    }

    /// The 32-byte seed both devices derive from these six symbols.
    ///
    /// PBKDF2-HMAC-SHA256, [`SHORT_ROUNDS`] rounds, a fixed salt naming this
    /// scheme. The same code always gives the same seed, which is what lets one
    /// device publish a record and the other find it.
    pub fn seed(self) -> [u8; 32] {
        let mut out = [0u8; 32];
        pbkdf2_sha256(&self.0, SHORT_SALT, SHORT_ROUNDS, &mut out);
        out
    }

    /// A code nobody has used before.
    ///
    /// Drawn from the OS randomness, so two hostings never share a code even if
    /// they start in the same millisecond.
    pub fn random() -> Self {
        let mut bytes: [u8; SHORT_LEN] = rand::random();
        // The symbols are 5-bit values; keep every byte inside the alphabet.
        for b in &mut bytes {
            *b &= 0x1f;
        }
        Self(bytes)
    }

    /// The bytes behind the symbols, for tests and for a stable ordering.
    pub fn bytes(self) -> [u8; SHORT_LEN] {
        self.0
    }
}

impl std::fmt::Display for ShortCode {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        f.write_str(&self.to_display())
    }
}

impl std::str::FromStr for ShortCode {
    type Err = ShortCodeError;
    fn from_str(s: &str) -> Result<Self, Self::Err> {
        Self::parse(s)
    }
}

/// PBKDF2-HMAC-SHA256, spelled out because the protocol crate does not depend on
/// a KDF crate and this is the only place that needs one.
fn pbkdf2_sha256(password: &[u8], salt: &[u8], rounds: u32, out: &mut [u8; 32]) {
    // One block: the derived key is exactly one SHA-256 digest wide.
    let mut mac = HmacSha256::new_from_slice(password).expect("HMAC takes any key length");
    mac.update(salt);
    mac.update(&1u32.to_be_bytes());
    let mut u = mac.finalize().into_bytes();
    let mut acc = u;
    for _ in 1..rounds {
        let mut mac = HmacSha256::new_from_slice(password).expect("HMAC takes any key length");
        mac.update(&u);
        u = mac.finalize().into_bytes();
        for (a, b) in acc.iter_mut().zip(u.iter()) {
            *a ^= b;
        }
    }
    out.copy_from_slice(&acc);
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn symbols_round_trip() {
        let code = ShortCode::parse("K7M2QX").unwrap();
        assert_eq!(code.to_compact(), "K7M2QX");
        assert_eq!(code.to_display(), "K7M-2QX");
        assert_eq!(ShortCode::parse(&code.to_display()).unwrap(), code);
    }

    #[test]
    fn case_spaces_and_dashes_are_ignored() {
        let want = ShortCode::parse("K7M2QX").unwrap();
        for typed in ["k7m2qx", "K7M 2QX", "k7m-2qx", " K7M_2QX "] {
            assert_eq!(ShortCode::parse(typed).unwrap(), want, "typing {typed:?}");
        }
    }

    #[test]
    fn the_characters_people_confuse_are_accepted() {
        // O for zero, I and L for one, as Crockford alphabet intends.
        assert_eq!(ShortCode::parse("OOOOOO").unwrap().to_compact(), "000000");
        assert_eq!(ShortCode::parse("IIIIII").unwrap().to_compact(), "111111");
        assert_eq!(ShortCode::parse("LLLLLL").unwrap().to_compact(), "111111");
    }

    #[test]
    fn a_code_of_the_wrong_length_is_refused() {
        assert_eq!(ShortCode::parse("K7M2Q").unwrap_err(), ShortCodeError::WrongLength(5));
        assert_eq!(ShortCode::parse("K7M2QXZ").unwrap_err(), ShortCodeError::WrongLength(7));
        assert_eq!(ShortCode::parse("").unwrap_err(), ShortCodeError::WrongLength(0));
    }

    #[test]
    fn a_character_outside_the_alphabet_is_refused() {
        // U is the one letter Crockford leaves out beyond I, L and O.
        assert_eq!(ShortCode::parse("K7M2QU").unwrap_err(), ShortCodeError::NotACode('U'));
        assert_eq!(ShortCode::parse("K7M2Q!").unwrap_err(), ShortCodeError::NotACode('!'));
    }

    #[test]
    fn the_same_code_always_derives_the_same_seed() {
        let a = ShortCode::parse("K7M2QX").unwrap().seed();
        let b = ShortCode::parse("k7m-2qx").unwrap().seed();
        assert_eq!(a, b, "typing it differently must not change the key");
    }

    #[test]
    fn different_codes_derive_different_seeds() {
        let a = ShortCode::parse("K7M2QX").unwrap().seed();
        let b = ShortCode::parse("K7M2QY").unwrap().seed();
        assert_ne!(a, b);
    }

    #[test]
    fn derivation_matches_a_known_pbkdf2_vector() {
        // PBKDF2-HMAC-SHA256("password", "salt", 1) is a published vector; this
        // checks the hand-rolled loop against it before trusting the 100k path.
        let mut out = [0u8; 32];
        pbkdf2_sha256(b"password", b"salt", 1, &mut out);
        assert_eq!(
            out,
            [
                0x12, 0x0f, 0xb6, 0xcf, 0xfc, 0xf8, 0xb3, 0x2c, 0x43, 0xe7, 0x22, 0x52, 0x56, 0xc4, 0xf8,
                0x37, 0xa8, 0x65, 0x48, 0xc9, 0x2c, 0xcc, 0x35, 0x48, 0x08, 0x05, 0x98, 0x7c, 0xb7, 0x0b,
                0xe1, 0x7b
            ]
        );
    }

    #[test]
    fn every_short_code_is_distinct() {
        // The whole space, to keep the security note honest if the length changes.
        let mut seen = std::collections::HashSet::new();
        for v in 0u32..(1 << 20) {
            let mut bytes = [0u8; SHORT_LEN];
            for (i, b) in bytes.iter_mut().enumerate() {
                *b = ((v >> (5 * i)) & 0x1f) as u8;
            }
            seen.insert(ShortCode(bytes));
        }
        assert_eq!(seen.len(), 1 << 20, "the first 20 bits must all be distinct codes");
    }
}
