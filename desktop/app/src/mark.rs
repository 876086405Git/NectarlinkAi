// SPDX-License-Identifier: GPL-3.0-or-later
//! The Weavela mark, the Woven Link (`assets/brand/icon-master.png`): a phone and a
//! monitor, the two things this app joins, linked by a woven infinity loop,
//! on a deep navy tile. Every shape carries a turquoise-to-amber gradient, the
//! same one top to bottom, so the three read as one woven thing.
//!
//! The artwork itself is the designed PNG set in `assets/brand`, at ten sizes;
//! [`render`] hands back the nearest one, scaled when the size asked for is
//! between them. Drawing it in code was tried and dropped: the pixels here are
//! the designer's, not an approximation of them. The one-colour glyph (tray,
//! menu bar, symbolic icon, the app's own mark) keeps just the woven loop, and
//! is drawn in code at any size, heavier below [`KNOCKOUT_FROM`] device pixels
//! so it survives a 16 px tray.

/// The woven loop: two rings that touch in the middle, an infinity sign,
/// sitting between the phone and the monitor.
const LOOP_CX: f32 = 44.0;
const LOOP_CY: f32 = 50.0;
/// Each ring's radius. The two overlap rather than just touching, so the mark
/// reads as one woven thing at small sizes instead of two dots.
const RING_R: f32 = 7.5;
/// How far the two rings overlap. Zero means they touch: an overlap would
/// merge their holes into one blob at small sizes, which reads as a peanut
/// rather than a woven loop.
const RING_OVERLAP: f32 = 0.0;
/// How thick the loop is drawn.
const LOOP_STROKE: f32 = 3.2;

/// The one-colour glyph's loop: sized so the whole mark fits the 24-unit
/// viewBox with a little margin, since a path that overflows is clipped.
const GLYPH_SCALE: f32 = 1.0;
/// From this many device pixels up, the one-colour glyph uses the heavier
/// form; below it an even heavier one.
#[allow(dead_code)]
pub const KNOCKOUT_FROM: usize = 32;

/// Supersampling grid per pixel (SS×SS samples) for smooth edges.
const SS: usize = 4;

/// The artwork, at every size the app asks for. Each size is its own PNG so
/// the small ones stay sharp; `cargo xtask icons` does not touch these.
mod art {
    pub const S16: &[u8] = include_bytes!("../../../assets/brand/icon-16.png");
    pub const S20: &[u8] = include_bytes!("../../../assets/brand/icon-20.png");
    pub const S24: &[u8] = include_bytes!("../../../assets/brand/icon-24.png");
    pub const S32: &[u8] = include_bytes!("../../../assets/brand/icon-32.png");
    pub const S40: &[u8] = include_bytes!("../../../assets/brand/icon-40.png");
    pub const S48: &[u8] = include_bytes!("../../../assets/brand/icon-48.png");
    pub const S64: &[u8] = include_bytes!("../../../assets/brand/icon-64.png");
    pub const S128: &[u8] = include_bytes!("../../../assets/brand/icon-128.png");
    pub const S256: &[u8] = include_bytes!("../../../assets/brand/icon-256.png");
    pub const S512: &[u8] = include_bytes!("../../../assets/brand/icon-512.png");

    /// The artwork nearest `size`, and that artwork's own side.
    pub fn nearest(size: usize) -> (&'static [u8], usize) {
        const ALL: [(usize, &[u8]); 10] = [
            (16, S16),
            (20, S20),
            (24, S24),
            (32, S32),
            (40, S40),
            (48, S48),
            (64, S64),
            (128, S128),
            (256, S256),
            (512, S512),
        ];
        let mut best = ALL[0];
        let mut best_gap = usize::MAX;
        for &(side, bytes) in &ALL {
            let gap = side.abs_diff(size);
            if gap < best_gap {
                best = (side, bytes);
                best_gap = gap;
            }
        }
        (best.1, best.0)
    }
}

/// Renders the mark as straight-alpha RGBA, row by row, `size`×`size`.
/// The pixels come from the artwork in `assets/brand`, so what the app draws
/// is exactly what was designed; a size with no artwork of its own is scaled
/// from the nearest one.
pub fn render(size: usize) -> Vec<u8> {
    let (png, side) = art::nearest(size);
    let rgba = decode_png(png, side);
    if side == size {
        return rgba;
    }
    scale_rgba(&rgba, side, size)
}

/// Decodes a straight-alpha RGBA PNG, at a known side, undoing the per-row
/// filters a normal encoder writes.
fn decode_png(png: &[u8], side: usize) -> Vec<u8> {
    // The IDAT chunks, concatenated.
    let mut data = Vec::new();
    let mut at = 8;
    while at + 8 <= png.len() {
        let len = u32::from_be_bytes(png[at..at + 4].try_into().unwrap()) as usize;
        let kind = &png[at + 4..at + 8];
        if kind == b"IDAT" {
            data.extend_from_slice(&png[at + 8..at + 8 + len]);
        }
        at += 12 + len;
    }
    let raw = miniz_oxide::inflate::decompress_to_vec_zlib(&data).expect("the artwork's PNG data");
    let stride = side * 4 + 1;
    let mut out = vec![0u8; side * side * 4];
    let bpp = 4;
    for (y, row) in raw.chunks_exact(stride).enumerate() {
        let filter = row[0];
        let line = &row[1..];
        let cur_start = y * side * 4;
        let prev_start = if y > 0 { (y - 1) * side * 4 } else { 0 };
        for i in 0..side * 4 {
            let a = if i >= bpp { out[cur_start + i - bpp] } else { 0 };
            let b = if y > 0 { out[prev_start + i] } else { 0 };
            let c = if y > 0 && i >= bpp { out[prev_start + i - bpp] } else { 0 };
            let x = line[i];
            out[cur_start + i] = match filter {
                0 => x,
                1 => x.wrapping_add(a),
                2 => x.wrapping_add(b),
                3 => x.wrapping_add(((a as u16 + b as u16) / 2) as u8),
                4 => {
                    // Paeth.
                    let p = a as i16 + b as i16 - c as i16;
                    let pa = (p - a as i16).abs();
                    let pb = (p - b as i16).abs();
                    let pc = (p - c as i16).abs();
                    let pred = if pa <= pb && pa <= pc {
                        a
                    } else if pb <= pc {
                        b
                    } else {
                        c
                    };
                    x.wrapping_add(pred)
                }
                _ => x,
            };
        }
    }
    out
}

/// Scales straight-alpha RGBA from `from` to `to`, averaging the pixels each
/// destination pixel covers so the edges stay smooth.
fn scale_rgba(src: &[u8], from: usize, to: usize) -> Vec<u8> {
    let mut out = vec![0u8; to * to * 4];
    let ratio = from as f32 / to as f32;
    for y in 0..to {
        for x in 0..to {
            let x0 = (x as f32 * ratio) as usize;
            let y0 = (y as f32 * ratio) as usize;
            let x1 = (((x + 1) as f32 * ratio) as usize).min(from);
            let y1 = (((y + 1) as f32 * ratio) as usize).min(from);
            let mut sum = [0u32; 4];
            let mut count = 0u32;
            for sy in y0..y1.max(y0 + 1) {
                for sx in x0..x1.max(x0 + 1) {
                    let i = (sy.min(from - 1) * from + sx.min(from - 1)) * 4;
                    for c in 0..4 {
                        sum[c] += u32::from(src[i + c]);
                    }
                    count += 1;
                }
            }
            let i = (y * to + x) * 4;
            for c in 0..4 {
                out[i + c] = (sum[c] / count.max(1)) as u8;
            }
        }
    }
    out
}

/// Whether (x, y) is on the woven loop: two rings that touch in the middle,
/// drawn as a thick band, so the infinity reads at every size and its
/// geometry is exact rather than approximated.
fn loop_band(x: f32, y: f32, half: f32) -> bool {
    let half = half / 2.0;
    // Each ring: a circle of radius RING_R, its centre at LOOP_CX ± RING_R,
    // so the two touch at the loop's own centre.
    let offset = RING_R * 2.0 - RING_OVERLAP;
    for side in [-1.0f32, 1.0] {
        let cx = LOOP_CX + side * offset / 2.0;
        let d = ((x - cx).powi(2) + (y - LOOP_CY).powi(2)).sqrt();
        // The band: within `half` of the circle's own radius.
        if (d - RING_R).abs() <= half {
            return true;
        }
    }
    false
}

/// The one-colour glyph's sizes in the design grid.
struct GlyphGeometry {
    /// The woven loop's thickness.
    stroke: f32,
}

impl GlyphGeometry {
    fn for_size(size: usize) -> Self {
        if size < KNOCKOUT_FROM {
            // A little heavier, so the loop holds together at 16 px, but not so
            // much that the band closes the holes it is drawn around.
            GlyphGeometry { stroke: LOOP_STROKE + 1.0 }
        } else {
            GlyphGeometry { stroke: LOOP_STROKE + 0.8 }
        }
    }
}

/// The mark in one colour, for the tray: the woven loop only, no tile and no
/// devices, a little larger so it fills the square like other tray icons.
/// Straight-alpha RGBA, `size`×`size`.
// Only the Windows tray and the macOS menu bar draw it; the build script and
// the other systems compile this file too.
#[allow(dead_code)]
pub fn render_glyph(size: usize, color: [u8; 3]) -> Vec<u8> {
    let g = GlyphGeometry::for_size(size);
    let unit = 100.0 / size as f32;
    let mut out = vec![0u8; size * size * 4];
    for py in 0..size {
        for px in 0..size {
            let mut inside = 0usize;
            for sy in 0..SS {
                for sx in 0..SS {
                    let x = (px as f32 + (sx as f32 + 0.5) / SS as f32) * unit;
                    let y = (py as f32 + (sy as f32 + 0.5) / SS as f32) * unit;
                    // Back into the design grid, scaled up to fill the square.
                    let (gx, gy) =
                        (LOOP_CX + (x - 50.0) / GLYPH_SCALE, LOOP_CY + (y - LOOP_CY) / GLYPH_SCALE);
                    if loop_band(gx, gy, g.stroke) {
                        inside += 1;
                    }
                }
            }
            if inside == 0 {
                continue;
            }
            let i = (py * size + px) * 4;
            out[i..i + 3].copy_from_slice(&color);
            out[i + 3] = ((inside as f32 / (SS * SS) as f32) * 255.0).round() as u8;
        }
    }
    out
}

/// The one-colour glyph as closed outlines in the 100×100 grid (y down),
/// scaled as [`render_glyph`] draws it, for vector uses: the Linux symbolic
/// icon and the app's own mark (`cargo xtask icons` writes both). `large`
/// picks the form drawn from [`KNOCKOUT_FROM`] device pixels up. Every
/// outline winds the same way, so a nonzero fill unites them.
#[allow(dead_code)]
pub fn glyph_outlines(large: bool) -> Vec<Vec<(f32, f32)>> {
    let g = GlyphGeometry::for_size(if large { KNOCKOUT_FROM } else { 16 });
    // The band is the set of points within g.stroke/2 of the curve, so trace
    // the curve's two lobes as one closed outline each: out along the top,
    // back along the bottom, both offset by half the stroke.
    let mut outlines = loop_outline(LOOP_CX, LOOP_CY, RING_R, g.stroke / 2.0);
    // The glyph sits on its own 24-unit grid, centred, because the tray and the
    // window draw it in a square of its own: the tile's coordinates (LOOP_CX,
    // LOOP_CY) would push it off that grid and clip it.
    // The glyph spans four ring radii plus the band across, and two radii plus
    // the band down. It is recentred on the 100-unit design grid, not the
    // 24-unit one: [`svg_path`] scales the grid down itself, so scaling here
    // as well would shrink the mark twice over.
    let span_x = RING_R * 4.0 + g.stroke;
    let scale = GLYPH_SCALE * 90.0 / span_x;
    for (i, outline) in outlines.iter_mut().enumerate() {
        for p in outline.iter_mut() {
            *p = (50.0 + (p.0 - LOOP_CX) * scale, 50.0 + (p.1 - LOOP_CY) * scale);
        }
        // Even indexes are outer edges, odd ones the holes inside them.
        let want_positive = i % 2 == 0;
        // Outer edges wind clockwise (positive area), holes the other way, so
        // a nonzero fill leaves the band between them.
        let is_positive = signed_area(outline) > 0.0;
        if want_positive != is_positive {
            outline.reverse();
        }
    }
    outlines
}

/// The woven loop as closed outlines: for each ring, an outer and an inner
/// circle wound opposite ways, so a nonzero fill leaves the band between them.
fn loop_outline(cx: f32, cy: f32, ring_r: f32, half: f32) -> Vec<Vec<(f32, f32)>> {
    const STEPS: usize = 96;
    let mut outlines = Vec::with_capacity(4);
    // The two rings overlap, so their centres sit closer than two radii.
    let offset = ring_r * 2.0 - RING_OVERLAP;
    let _ = ring_r;
    for side in [-1.0f32, 1.0] {
        let centre = cx + side * offset / 2.0;
        // The ring's outer edge, then its inner one.
        for r in [ring_r + half, (ring_r - half).max(0.5)] {
            let mut ring = Vec::with_capacity(STEPS);
            for i in 0..STEPS {
                let a = i as f32 / STEPS as f32 * std::f32::consts::TAU;
                ring.push((centre + a.cos() * r, cy + a.sin() * r));
            }
            outlines.push(ring);
        }
    }
    outlines
}

/// The outlines as SVG path data, scaled from the 100-unit grid to `grid`
/// units, with two decimals.
#[allow(dead_code)]
pub fn svg_path(outlines: &[Vec<(f32, f32)>], grid: f32) -> String {
    let scale = grid / 100.0;
    let mut d = String::new();
    for outline in outlines {
        for (i, p) in outline.iter().enumerate() {
            let command = if i == 0 { "M" } else { "L" };
            let x = number(p.0 * scale);
            let y = number(p.1 * scale);
            d.push_str(&format!("{command}{x} {y}"));
        }
        d.push('Z');
    }
    d
}

/// A coordinate with at most two decimals and no trailing zeros.
fn number(v: f32) -> String {
    let text = format!("{v:.2}");
    let text = text.trim_end_matches('0').trim_end_matches('.');
    if text == "-0" { "0".to_owned() } else { text.to_owned() }
}

/// The Linux symbolic icon (`desktop/packaging/linux/nectarlink-symbolic.svg`):
/// the fused glyph, since panels draw it at 16 to 24 px, as a fill that
/// panels recolor (GNOME by its #bebebe, KDE Plasma by `ColorScheme-Text`).
#[allow(dead_code)]
pub fn symbolic_svg() -> String {
    format!(
        "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"16\" height=\"16\" viewBox=\"0 0 100 100\">\n\
         \x20 <style type=\"text/css\" id=\"current-color-scheme\">.ColorScheme-Text {{ color: #bebebe; }}</style>\n\
         \x20 <path class=\"ColorScheme-Text\" fill=\"currentColor\" d=\"{}\"/>\n\
         </svg>\n",
        svg_path(&glyph_outlines(false), 100.0)
    )
}

/// Twice the signed area (positive: clockwise on a y-down screen).
fn signed_area(points: &[(f32, f32)]) -> f32 {
    let n = points.len();
    (0..n)
        .map(|i| {
            let (a, b) = (points[i], points[(i + 1) % n]);
            a.0 * b.1 - b.0 * a.1
        })
        .sum()
}

/// The mark as a PNG at `size` (zlib-compressed RGBA): the `.exe` icon's
/// 256 px frame and the Linux packages' hicolor icons.
#[allow(dead_code)]
pub fn render_png(size: usize) -> Vec<u8> {
    // The artwork is already a PNG at this size, so hand it over as it is.
    let (png, side) = art::nearest(size);
    if side == size {
        return png.to_vec();
    }
    encode_png(&render(size), size)
}

/// Straight-alpha RGBA rows as a PNG.
#[allow(dead_code)]
pub fn encode_png(rgba: &[u8], size: usize) -> Vec<u8> {
    let side = u32::try_from(size).expect("an icon size");
    let mut raw = Vec::with_capacity((size * 4 + 1) * size);
    for row in rgba.chunks_exact(size * 4) {
        // Filter type 0: the row as is.
        raw.push(0);
        raw.extend_from_slice(row);
    }
    let mut ihdr = Vec::with_capacity(13);
    ihdr.extend_from_slice(&side.to_be_bytes());
    ihdr.extend_from_slice(&side.to_be_bytes());
    // 8 bits per channel, RGBA, deflate, no filter variants, not interlaced.
    ihdr.extend_from_slice(&[8, 6, 0, 0, 0]);
    let mut png = b"\x89PNG\r\n\x1a\n".to_vec();
    for (kind, data) in [
        (b"IHDR", ihdr),
        (b"IDAT", miniz_oxide::deflate::compress_to_vec_zlib(&raw, 9)),
        (b"IEND", Vec::new()),
    ] {
        png.extend_from_slice(&u32::try_from(data.len()).expect("small").to_be_bytes());
        let start = png.len();
        png.extend_from_slice(kind);
        png.extend_from_slice(&data);
        let crc = crc32(&png[start..]);
        png.extend_from_slice(&crc.to_be_bytes());
    }
    png
}

/// CRC-32 (ISO 3309), as PNG chunks use.
fn crc32(bytes: &[u8]) -> u32 {
    let mut crc = 0xFFFF_FFFFu32;
    for &byte in bytes {
        crc ^= u32::from(byte);
        for _ in 0..8 {
            crc = if crc & 1 != 0 { (crc >> 1) ^ 0xEDB8_8320 } else { crc >> 1 };
        }
    }
    !crc
}

#[cfg(test)]
mod tests {
    use super::*;

    fn pixel(img: &[u8], size: usize, x: usize, y: usize) -> [u8; 4] {
        let i = (y * size + x) * 4;
        [img[i], img[i + 1], img[i + 2], img[i + 3]]
    }

    #[test]
    fn the_artwork_is_a_rounded_tile_with_a_gradient() {
        let size = 64;
        let img = render(size);
        assert_eq!(img.len(), size * size * 4);
        // The four corners are cut away, so the tile has rounded corners.
        for (x, y) in [(0, 0), (size - 1, 0), (0, size - 1), (size - 1, size - 1)] {
            assert_eq!(pixel(&img, size, x, y)[3], 0, "corner ({x}, {y})");
        }
        // The middle is opaque: that is the artwork.
        assert_eq!(pixel(&img, size, size / 2, size / 2)[3], 255, "opaque middle");
        // The artwork carries the turquoise-to-amber gradient: some pixel is
        // clearly turquoise (green and blue high, red low) and some clearly
        // amber (red high, blue low).
        let mut turquoise = false;
        let mut amber = false;
        for p in img.as_chunks::<4>().0 {
            if p[3] < 200 {
                continue;
            }
            if p[0] < 0x60 && p[1] > 0xC0 && p[2] > 0xC0 {
                turquoise = true;
            }
            if p[0] > 0xD0 && p[1] > 0x80 && p[2] < 0x80 {
                amber = true;
            }
        }
        assert!(turquoise, "the gradient's turquoise end");
        assert!(amber, "the gradient's amber end");
    }

    #[test]
    fn the_artwork_is_busy_where_the_devices_are() {
        let size = 128;
        let img = render(size);
        // The artwork has three elements across the middle band, so each third
        // of that band carries bright ink.
        let bright = |x: usize, y: usize| {
            let p = pixel(&img, size, x, y);
            p[3] == 255 && (p[0] as u32 + p[1] as u32 + p[2] as u32) > 0x150
        };
        let third = size / 3;
        for (lo, hi, name) in [(0, third, "left"), (third, third * 2, "middle"), (third * 2, size, "right")] {
            let found = (size / 4..size * 3 / 4).any(|y| (lo..hi).any(|x| bright(x, y)));
            assert!(found, "bright ink in the {name} third");
        }
    }

    #[test]
    fn the_artwork_scales_to_any_size() {
        // A size with no artwork of its own is scaled from the nearest one, so
        // the app can still ask for anything.
        for size in [17, 21, 36, 56, 100, 300] {
            let img = render(size);
            assert_eq!(img.len(), size * size * 4, "{size}");
            assert!(img.as_chunks::<4>().0.iter().any(|p| p[3] == 255), "{size} has opaque pixels");
        }
    }

    #[test]
    fn the_glyph_is_one_colour_on_nothing() {
        for size in [16, 20, 24, 32] {
            let img = render_glyph(size, [255, 255, 255]);
            assert_eq!(pixel(&img, size, 0, 0)[3], 0, "corner at {size}");
            assert!(img.chunks(4).all(|p| p[3] == 0 || p[..3] == [255, 255, 255]));
            // The loop's two lobes: something drawn left and right of centre.
            let drawn =
                |x0: usize, x1: usize| (0..size).any(|y| (x0..x1).any(|x| pixel(&img, size, x, y)[3] > 128));
            assert!(drawn(0, size / 2) && drawn(size / 2, size), "loop at {size}");
        }
    }

    #[test]
    fn the_glyph_gets_heavier_below_32_px() {
        assert!(GlyphGeometry::for_size(16).stroke > GlyphGeometry::for_size(64).stroke);
    }

    #[test]
    fn the_small_glyph_keeps_both_holes_open() {
        // The extra weight the small form adds must not close the band's own
        // holes: at 16 px each lobe needs a pixel inside it that is mostly
        // clear, or the woven loop reads as two filled dots (#6cf1fed).
        let size = 16;
        let img = render_glyph(size, [255, 255, 255]);
        let unit = 100.0 / size as f32;
        let half = GlyphGeometry::for_size(size).stroke / 2.0;
        for side in [-1.0f32, 1.0] {
            let cx = LOOP_CX + side * (RING_R * 2.0 - RING_OVERLAP) / 2.0;
            let lightest = (0..size)
                .flat_map(|py| (0..size).map(move |px| (px, py)))
                .filter(|&(px, py)| {
                    let (x, y) = ((px as f32 + 0.5) * unit, (py as f32 + 0.5) * unit);
                    let (gx, gy) =
                        (LOOP_CX + (x - 50.0) / GLYPH_SCALE, LOOP_CY + (y - LOOP_CY) / GLYPH_SCALE);
                    (gx - cx).hypot(gy - LOOP_CY) < RING_R - half
                })
                .map(|(px, py)| pixel(&img, size, px, py)[3])
                .min()
                .expect("the hole has a pixel at its centre");
            assert!(lightest < 100, "hole at {side:?} is {lightest} ink");
        }
    }

    /// Whether `p` is inside `outline` (even-odd).
    fn contains(outline: &[(f32, f32)], p: (f32, f32)) -> bool {
        let mut inside = false;
        for i in 0..outline.len() {
            let (a, b) = (outline[i], outline[(i + 1) % outline.len()]);
            if (a.1 > p.1) != (b.1 > p.1) && p.0 < a.0 + (p.1 - a.1) / (b.1 - a.1) * (b.0 - a.0) {
                inside = !inside;
            }
        }
        inside
    }

    #[test]
    fn the_outlines_are_a_closed_band() {
        // The outlines draw the Linux symbolic icon, a one-colour version of
        // the loop. They are a band: an outer edge and the hole inside it.
        for large in [false, true] {
            let outlines = glyph_outlines(large);
            assert_eq!(outlines.len(), 4, "two rings, each an outer and an inner edge");
            assert!(signed_area(&outlines[0]) > 0.0, "first ring's outer edge");
            assert!(signed_area(&outlines[1]) < 0.0, "first ring's hole");
            assert!(signed_area(&outlines[2]) > 0.0, "second ring's outer edge");
            assert!(signed_area(&outlines[3]) < 0.0, "second ring's hole");
            // The band is centred on the loop, so its middle is empty.
            let centre = (LOOP_CX, LOOP_CY);
            let covered = outlines.iter().filter(|o| contains(o, centre)).count();
            assert_eq!(covered % 2, 0, "the loop's middle is empty");
        }
    }

    #[test]
    fn the_symbolic_icon_is_a_recolourable_fill() {
        let svg = symbolic_svg();
        assert!(svg.contains("ColorScheme-Text") && svg.contains("#bebebe") && svg.contains("currentColor"));
        assert!(!svg.contains("stroke"));
        assert_eq!(svg.matches('Z').count(), 4, "two rings, each with two edges");
        // The checked-in copy (packages and the Linux tray use it) is current;
        // `cargo xtask icons` rewrites it.
        let checked_in = include_str!("../../packaging/linux/nectarlink-symbolic.svg");
        assert_eq!(checked_in.replace("\r\n", "\n"), svg, "run `cargo xtask icons`");
    }

    #[test]
    fn the_png_holds_the_rendered_pixels() {
        let size = 48;
        let png = render_png(size);
        assert_eq!(&png[..8], b"\x89PNG\r\n\x1a\n");
        assert_eq!(&png[12..16], b"IHDR");
        assert_eq!(u32::from_be_bytes(png[16..20].try_into().unwrap()), 48);
        // The artwork is handed over as it is, so it decodes to the pixels
        // render() returns at the same size.
        assert_eq!(decode_png(&png, size), render(size));
    }

    #[test]
    fn renders_every_tray_size() {
        for size in [16, 20, 24, 32, 48, 64, 256] {
            let img = render(size);
            assert!(img.chunks(4).any(|p| p[3] == 255), "{size}px has an opaque tile");
        }
    }
}
