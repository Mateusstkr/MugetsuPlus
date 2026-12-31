use std::{io::Write, process::{Child, Command, Stdio}, sync::{Mutex, OnceLock}};
use url::Url;

static OWNER: OnceLock<usize> = OnceLock::new();
static PANEL: Mutex<Option<Child>> = Mutex::new(None);

pub fn attach(hwnd: usize) {
    let _ = OWNER.set(hwnd);
}

pub fn game_site(url: &Url) -> bool {
    url.port().is_none() && url.host_str().is_some_and(|host| {
        matches!(host, "aqwwiki.wikidot.com" | "www.aqwwiki.wikidot.com" | "aq.com" | "artix.com")
            || host.ends_with(".aq.com") || host.ends_with(".artix.com")
    })
}

pub fn open(url: &Url) -> bool {
    let Some(owner) = OWNER.get() else { return false };
    if !matches!(url.scheme(), "http" | "https")
        || url.host_str().is_none() {
        return false;
    }
    // Never fall back to an external browser for a launcher web link.
    if !url.username().is_empty() || url.password().is_some() || url.as_str().len() > 30_000 {
        tracing::warn!("Cannot open a URL with embedded credentials or excessive length");
        return true;
    }
    let mut target = url.clone();
    if url.host_str() == Some("www.aqwwiki.wikidot.com") {
        let _ = target.set_host(Some("aqwwiki.wikidot.com"));
    }
    if target.host_str() == Some("account.aq.com") && url.port().is_none() {
        let _ = target.set_scheme("https");
    }
    let mut panel = PANEL.lock().unwrap_or_else(|err| err.into_inner());
    if let Some(child) = panel.as_mut()
        && matches!(child.try_wait(), Ok(None))
        && let Some(input) = child.stdin.as_mut()
        && writeln!(input, "{target}").is_ok() {
        return true;
    }
    let Ok(exe) = std::env::current_exe() else { return true };
    let Some(root) = exe.parent() else { return true };
    match Command::new(root.join("Core/Wiki/Wiki.exe"))
        .arg(owner.to_string()).arg(target.as_str())
        .stdin(Stdio::piped()).spawn() {
        Ok(child) => { *panel = Some(child); true }
        Err(error) => { tracing::error!("Web panel: {error}"); true }
    }
}

// The top-level winit window keeps its frame, input and fullscreen state.
// Only the GPU surface and the WebView host are sized inside its client area.
use std::{num::NonZeroIsize, ptr::{null, null_mut}, sync::Arc};
use windows_sys::{core::w, Win32::UI::WindowsAndMessaging::*};
use winit::{
    dpi::PhysicalSize,
    raw_window_handle::{DisplayHandle, HandleError, HasDisplayHandle, HasWindowHandle,
        RawWindowHandle, WindowHandle, Win32WindowHandle},
    window::Window,
};

pub const LAYOUT_CHANGED: u32 = WM_APP + 0x574;
static GAME: OnceLock<NonZeroIsize> = OnceLock::new();

pub struct GameSurface {
    parent: Arc<Window>,
    handle: Win32WindowHandle,
}

impl HasDisplayHandle for GameSurface {
    fn display_handle(&self) -> Result<DisplayHandle<'_>, HandleError> {
        self.parent.display_handle()
    }
}

impl HasWindowHandle for GameSurface {
    fn window_handle(&self) -> Result<WindowHandle<'_>, HandleError> {
        // The parent is kept alive by the surface. Windows destroys its child with it.
        Ok(unsafe { WindowHandle::borrow_raw(RawWindowHandle::Win32(self.handle)) })
    }
}

pub fn game_surface(parent: Arc<Window>) -> anyhow::Result<GameSurface> {
    let RawWindowHandle::Win32(mut handle) = parent.window_handle()?.as_raw() else {
        anyhow::bail!("Expected a Win32 window");
    };
    let size = parent.inner_size();
    // A static control without SS_NOTIFY passes mouse input through to winit.
    const SS_BLACKRECT: u32 = 4;
    let child = unsafe {
        CreateWindowExW(0, w!("STATIC"), null(),
            WS_CHILD | WS_VISIBLE | WS_CLIPSIBLINGS | SS_BLACKRECT,
            0, 0, size.width as i32, size.height as i32,
            handle.hwnd.get() as _, null_mut(),
            handle.hinstance.map_or(null_mut(), |h| h.get() as _), null())
    };
    handle.hwnd = NonZeroIsize::new(child as isize).ok_or_else(std::io::Error::last_os_error)?;
    let _ = GAME.set(handle.hwnd);
    Ok(GameSurface { parent, handle })
}

pub fn layout(mut size: PhysicalSize<u32>, scale: f64) -> PhysicalSize<u32> {
    let (Some(owner), Some(game)) = (OWNER.get(), GAME.get()) else { return size };
    if size.width == 0 || size.height == 0 {
        return size;
    }
    // Query the actual child each time so a closed or crashed panel cannot leave a gap.
    unsafe {
        let panel = FindWindowExW(*owner as _, null_mut(), w!("MugetsuPlusWiki"), null());
        let flags = SWP_NOZORDER | SWP_NOACTIVATE;
        let mode = if panel.is_null() { 0 } else {
            GetPropW(panel, w!("MugetsuWikiLayout")) as usize
        };
        if mode == 3 {
            // Cover the game without changing its viewport or the window state.
            SetWindowPos(panel, null_mut(), 0, 0, size.width as i32, size.height as i32,
                SWP_NOACTIVATE | SWP_ASYNCWINDOWPOS | SWP_SHOWWINDOW);
        } else if mode != 0 {
            let wide = mode == 2;
            let percent = if wide { 49 } else { 35 };
            let width = (size.width * percent / 100)
                .max((340.0 * scale) as u32).min(size.width / 2);
            size.width -= width;
            SetWindowPos(panel, null_mut(), size.width as i32, 0, width as i32,
                size.height as i32, flags | SWP_ASYNCWINDOWPOS | SWP_SHOWWINDOW);
        }
        SetWindowPos(game.get() as _, null_mut(), 0, 0, size.width as i32,
            size.height as i32, flags);
    }
    size
}
