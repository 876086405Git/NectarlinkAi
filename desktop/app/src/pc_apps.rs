// SPDX-License-Identifier: GPL-3.0-or-later
//! The PC's installed apps, for a paired device (`docs/protocol/apps.md`):
//! what its Start menu offers, each with its icon, and starting one when
//! asked.
//!
//! Windows keeps the Start menu as shortcuts, so an app is found by walking
//! the two Programs folders and resolving each `.lnk` through `IShellLinkW`.
//! Icons come from `IShellItemImageFactory`, which is what Explorer itself
//! draws with, so a 256px icon is the real artwork rather than a scaled-up
//! 32px one.

use std::path::{Path, PathBuf};

use nectarlink_core::AppEntry;

use crate::settings;

/// How big an icon is before it is encoded: the card shows it at 48, and a
/// 96px square survives a 2x display without looking soft.
const ICON_PX: i32 = 96;

/// The most apps listed: more than this and a viewer could not show them all
/// at once anyway, and the answer would not fit one frame with icons.
const MAX_APPS: usize = 200;

/// The apps this PC has installed, with icons, when the setting allows it.
pub fn apps_list() -> Result<Vec<AppEntry>, nectarlink_core::Error> {
    if !settings::share_pc_apps() {
        return Err(nectarlink_core::Error::Denied);
    }
    Ok(collect_apps(ICON_PX))
}

/// Starts the app named by `target`, which must be one this PC listed.
pub fn apps_open(target: &str) -> Result<bool, nectarlink_core::Error> {
    if !settings::share_pc_apps() {
        return Err(nectarlink_core::Error::Denied);
    }
    // The list is the allow-list: a target this PC would not list is not
    // something a paired device gets to run.
    let known = collect_apps(0);
    let Some(app) = known.iter().find(|a| a.target == target) else {
        return Err(nectarlink_core::Error::Denied);
    };
    start(&app.target, app.args.as_deref()).map_err(nectarlink_core::Error::Protocol)
}

/// Walks the Start menu for apps, with icons at `icon_px` (0 for none).
fn collect_apps(icon_px: i32) -> Vec<AppEntry> {
    let mut out = Vec::new();
    for root in start_menu_roots() {
        walk(&root, icon_px, &mut out);
    }
    // A per-user and a machine-wide shortcut often point at the same program.
    out.sort_by(|a, b| a.target.to_lowercase().cmp(&b.target.to_lowercase()));
    out.dedup_by(|a, b| a.target.eq_ignore_ascii_case(&b.target));
    out.sort_by(|a, b| a.name.to_lowercase().cmp(&b.name.to_lowercase()));
    out.truncate(MAX_APPS);
    out
}

fn start_menu_roots() -> Vec<PathBuf> {
    let mut out = Vec::new();
    if let Ok(p) = std::env::var("ProgramData") {
        out.push(PathBuf::from(p).join("Microsoft\\Windows\\Start Menu\\Programs"));
    }
    if let Ok(p) = std::env::var("APPDATA") {
        out.push(PathBuf::from(p).join("Microsoft\\Windows\\Start Menu\\Programs"));
    }
    out
}

fn walk(dir: &Path, icon_px: i32, sink: &mut Vec<AppEntry>) {
    let Ok(entries) = std::fs::read_dir(dir) else {
        return;
    };
    for entry in entries.flatten() {
        let path = entry.path();
        if path.is_dir() {
            walk(&path, icon_px, sink);
            continue;
        }
        if !path.extension().is_some_and(|e| e.eq_ignore_ascii_case("lnk")) {
            continue;
        }
        let Some((target, args)) = resolve_lnk(&path) else {
            continue;
        };
        let Some(name) = path.file_stem().and_then(|s| s.to_str()) else {
            continue;
        };
        if name.is_empty() {
            continue;
        }
        sink.push(AppEntry {
            name: name.to_owned(),
            target,
            args,
            icon: if icon_px > 0 { icon_png(&path, icon_px) } else { None },
        });
    }
}
// ---- Windows ----

#[cfg(windows)]
#[allow(unsafe_code)]
mod imp {
    use std::path::Path;

    use windows::core::{Interface, PCWSTR};
    use windows::Win32::Foundation::MAX_PATH;
    use windows::Win32::Graphics::Gdi::{DeleteObject, GetDC, GetDIBits, GetObjectW, ReleaseDC, BITMAP, BITMAPINFO, BITMAPINFOHEADER, BI_RGB, DIB_RGB_COLORS, HBITMAP};
    use windows::Win32::System::Com::{
        CoCreateInstance, CoInitializeEx, CoUninitialize, IPersistFile, CLSCTX_INPROC_SERVER,
        COINIT_APARTMENTTHREADED, STGM,
    };
    use windows::Win32::UI::Shell::{
        IShellItemImageFactory, IShellLinkW, SHCreateItemFromParsingName, SIIGBF, SLGP_RAWPATH, ShellLink,
    };
    use windows::Win32::UI::WindowsAndMessaging::SW_SHOWNORMAL;

    /// A COM apartment for the duration of a call: these APIs are apartment
    /// threaded, and a worker thread has none of its own.
    struct Apartment(bool);

    impl Apartment {
        fn enter() -> Self {
            // Already in an apartment (MTA) is fine: IShellLink and
            // IShellItemImageFactory are registered for both.
            let hr = unsafe { CoInitializeEx(None, COINIT_APARTMENTTHREADED) };
            Self(hr.is_ok())
        }
    }

    impl Drop for Apartment {
        fn drop(&mut self) {
            if self.0 {
                unsafe { CoUninitialize() };
            }
        }
    }

    /// The program a shortcut points at, and the arguments it carries.
    pub fn resolve_lnk(lnk: &Path) -> Option<(String, Option<String>)> {
        let _apt = Apartment::enter();
        let target = unsafe { read_lnk(lnk) }?;
        if !target.0.to_ascii_lowercase().ends_with(".exe") {
            return None;
        }
        Some(target)
    }

    unsafe fn read_lnk(lnk: &Path) -> Option<(String, Option<String>)> {
        let link: IShellLinkW = unsafe { CoCreateInstance(&ShellLink, None, CLSCTX_INPROC_SERVER) }.ok()?;
        let persist: IPersistFile = link.cast().ok()?;
        let wide = to_wide(lnk.to_string_lossy().as_ref());
        unsafe { persist.Load(PCWSTR(wide.as_ptr()), STGM(0)) }.ok()?;

        let mut path_buf = vec![0u16; MAX_PATH as usize + 1];
        unsafe { link.GetPath(&mut path_buf, std::ptr::null_mut(), SLGP_RAWPATH.0 as u32) }.ok()?;
        let target = decode(&path_buf);
        if target.is_empty() {
            return None;
        }

        // INFOTIPSIZE (1024) is the documented bound for arguments.
        let mut args_buf = vec![0u16; 1025];
        let args = if unsafe { link.GetArguments(&mut args_buf) }.is_ok() {
            let a = decode(&args_buf);
            if a.is_empty() { None } else { Some(a) }
        } else {
            None
        };
        Some((target, args))
    }

    /// The icon Explorer would draw for `lnk`, as a base64 PNG.
    pub fn icon_png(lnk: &Path, px: i32) -> Option<String> {
        let _apt = Apartment::enter();
        let rgba = unsafe { icon_rgba(lnk, px) }?;
        let (w, h, pixels) = rgba;
        encode_png(w, h, &pixels)
    }

    /// `(width, height, RGBA8)` of the icon, straight from the shell.
    unsafe fn icon_rgba(lnk: &Path, px: i32) -> Option<(u32, u32, Vec<u8>)> {
        let wide = to_wide(lnk.to_string_lossy().as_ref());
        let factory: IShellItemImageFactory =
            unsafe { SHCreateItemFromParsingName(PCWSTR(wide.as_ptr()), None) }.ok()?;
        let hbm: HBITMAP = unsafe {
            factory.GetImage(windows::Win32::Foundation::SIZE { cx: px, cy: px }, SIIGBF(0))
        }
        .ok()?;
        let out = unsafe { bitmap_rgba(hbm) };
        let _ = unsafe { DeleteObject(hbm.into()) };
        out
    }

    unsafe fn bitmap_rgba(hbm: HBITMAP) -> Option<(u32, u32, Vec<u8>)> {
        let mut bm = BITMAP::default();
        if unsafe { GetObjectW(hbm.into(), std::mem::size_of::<BITMAP>() as i32, Some(&mut bm as *mut _ as *mut _)) } == 0 {
            return None;
        }
        let (w, h) = (bm.bmWidth, bm.bmHeight.abs());
        if w <= 0 || h <= 0 {
            return None;
        }
        let mut info = BITMAPINFO::default();
        info.bmiHeader = BITMAPINFOHEADER {
            biSize: std::mem::size_of::<BITMAPINFOHEADER>() as u32,
            biWidth: w,
            // Negative: top-down, so no flip is needed afterwards.
            biHeight: -h,
            biPlanes: 1,
            biBitCount: 32,
            biCompression: BI_RGB.0,
            ..Default::default()
        };
        let mut buf = vec![0u8; (w * h * 4) as usize];
        let dc = unsafe { GetDC(None) };
        let got = unsafe {
            GetDIBits(
                dc,
                hbm,
                0,
                h as u32,
                Some(buf.as_mut_ptr() as *mut _),
                &mut info,
                DIB_RGB_COLORS,
            )
        };
        unsafe { ReleaseDC(None, dc) };
        if got == 0 {
            return None;
        }
        // The shell hands back BGRA; PNG wants RGBA.
        for px in buf.chunks_exact_mut(4) {
            px.swap(0, 2);
        }
        Some((w as u32, h as u32, buf))
    }

    /// Starts `target` with `args`, as its shortcut would.
    pub fn start(target: &str, args: Option<&str>) -> Result<bool, String> {
        let file = to_wide(target);
        let params = args.map(to_wide);
        let r = unsafe {
            windows::Win32::UI::Shell::ShellExecuteW(
                None,
                windows::core::w!("open"),
                PCWSTR(file.as_ptr()),
                params.as_ref().map_or(PCWSTR::null(), |p| PCWSTR(p.as_ptr())),
                PCWSTR::null(),
                SW_SHOWNORMAL,
            )
        };
        // ShellExecuteW returns a value above 32 on success.
        Ok(r.0 as isize > 32)
    }

    /// A base64 PNG of RGBA pixels, through the encoder the app icon already uses.
    fn encode_png(w: u32, h: u32, rgba: &[u8]) -> Option<String> {
        if w != h {
            return None;
        }
        let png = crate::mark::encode_png(rgba, w as usize);
        Some(data_encoding::BASE64.encode(&png))
    }

    fn to_wide(s: &str) -> Vec<u16> {
        let mut v: Vec<u16> = s.encode_utf16().collect();
        v.push(0);
        v
    }

    fn decode(buf: &[u16]) -> String {
        let len = buf.iter().position(|&c| c == 0).unwrap_or(buf.len());
        String::from_utf16_lossy(&buf[..len])
    }
}

#[cfg(windows)]
use imp::{icon_png, resolve_lnk, start};

#[cfg(not(windows))]
fn resolve_lnk(_lnk: &Path) -> Option<(String, Option<String>)> {
    None
}

#[cfg(not(windows))]
fn icon_png(_lnk: &Path, _px: i32) -> Option<String> {
    None
}

#[cfg(not(windows))]
fn start(_target: &str, _args: Option<&str>) -> Result<bool, nectarlink_core::Error> {
    Err(nectarlink_core::Error::Unsupported)
}


#[cfg(test)]
mod tests {
    use super::*;

    /// This PC's Start menu is readable and yields real programs: the
    /// listing is what the service answers with.
    #[test]
    fn the_start_menu_lists_programs() {
        let apps = collect_apps(0);
        assert!(!apps.is_empty(), "the Start menu listed no apps");
        assert!(
            apps.iter().all(|a| a.target.to_ascii_lowercase().ends_with(".exe")),
            "a listed app is not a program"
        );
        assert!(apps.iter().all(|a| !a.name.is_empty()), "a listed app has no name");
    }

    /// Icons come back as PNG, and small enough to fit one answer.
    #[test]
    fn an_icon_is_a_small_png() {
        let apps = collect_apps(ICON_PX);
        let with_icon = apps.iter().filter(|a| a.icon.is_some()).count();
        assert!(with_icon > 0, "no app had an icon");
        for app in &apps {
            let Some(icon) = &app.icon else { continue };
            assert!(icon.len() <= 64 * 1024, "{}: icon is {} bytes", app.name, icon.len());
            use data_encoding::BASE64;
            let bytes = BASE64.decode(icon.as_bytes()).expect("base64");
            assert!(bytes.starts_with(b"\x89PNG"), "{}: not a PNG", app.name);
        }
    }

    /// The list is the allow-list: a target it did not name is refused.
    #[test]
    fn an_unlisted_target_is_refused() {
        let err = apps_open("C:\\Windows\\System32\\calc.exe").unwrap_err();
        assert!(matches!(err, nectarlink_core::Error::Denied), "got {err:?}");
    }
}
