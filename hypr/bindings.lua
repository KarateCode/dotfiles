-- Keep only your personal keybinding overrides here. Add new bindings or
-- unbind defaults before replacing them.

-- See current bindings and descriptions:
--   omarchy menu keybindings --print

-- To disable every Omarchy default binding, set this in
-- ~/.config/hypr/hyprland.lua before require("default.hypr.omarchy"), then add
-- only the bindings you want below:
--   omarchy_default_bindings = false

-- To disable all preinstalled app/webapp bindings, set:
--   omarchy_preinstalled_bindings = false

-- Add a new binding.
-- o.bind("SUPER + SHIFT + R", "SSH", "alacritty -e ssh your-server")

-- Change an existing binding by unbinding it first, then binding the key again.
-- This example changes SUPER+SPACE from the launcher to the Omarchy root menu.
-- hl.unbind("SUPER + SPACE")
-- o.bind("SUPER + SPACE", "Omarchy menu", "omarchy-menu toggle root")

-- Disable a default binding without replacing it.
-- hl.unbind("SUPER + SHIFT + B")

-- Logitech MX Keys examples:
-- o.bind("SUPER + SHIFT + S", nil, "omarchy-capture-screenshot")
-- o.bind("SUPER + H", nil, "voxtype record toggle")
-- o.bind("SUPER + PERIOD", nil, "omarchy-shell shell toggle omarchy.emojis")

-- 1. Clear the default Super bindings so they don't conflict
hl.unbind("SUPER + code:10")
hl.unbind("SUPER + code:11")
hl.unbind("SUPER + code:12")
hl.unbind("SUPER + code:13")
hl.unbind("SUPER + code:14")
hl.unbind("SUPER + code:15")
hl.unbind("SUPER + code:16")
hl.unbind("SUPER + code:17")
hl.unbind("SUPER + code:18")
-- 2. Bind your new keys (e.g., mapping to Alt + Number)
-- Syntax: o.bind("KEYS", "Description/Label", "Hyprland Dispatcher")
-- o.bind("ALT + 1", "Switch to workspace 1", { dispatch = "workspace, 1" })

o.bind("ALT + 1", "Switch to workspace 1", function()
    hl.dispatch(hl.dsp.focus({ workspace = "1" }))
end)
o.bind("ALT + 2", "Switch to workspace 2", function()
    hl.dispatch(hl.dsp.focus({ workspace = "2" }))
end)
o.bind("ALT + 3", "Switch to workspace 3", function()
    hl.dispatch(hl.dsp.focus({ workspace = "3" }))
end)
o.bind("ALT + 4", "Switch to workspace 4", function()
    hl.dispatch(hl.dsp.focus({ workspace = "4" }))
end)
o.bind("ALT + 5", "Switch to workspace 5", function()
    hl.dispatch(hl.dsp.focus({ workspace = "5" }))
end)
o.bind("ALT + 6", "Switch to workspace 6", function()
    hl.dispatch(hl.dsp.focus({ workspace = "6" }))
end)
o.bind("ALT + 7", "Switch to workspace 7", function()
    hl.dispatch(hl.dsp.focus({ workspace = "7" }))
end)
o.bind("ALT + 8", "Switch to workspace 8", function()
    hl.dispatch(hl.dsp.focus({ workspace = "8" }))
end)
o.bind("ALT + 9", "Switch to workspace 9", function()
    hl.dispatch(hl.dsp.focus({ workspace = "9" }))
end)

hl.unbind("SUPER + SHIFT + ALT + G")

o.bind("SUPER + SHIFT + ALT + C", "Switch to workspace 1", function()
    hl.dispatch(hl.dsp.focus({ workspace = "1" }))
end)
o.bind("SUPER + SHIFT + ALT + G", "Switch to workspace 2", function()
    hl.dispatch(hl.dsp.focus({ workspace = "2" }))
end)
o.bind("SUPER + SHIFT + ALT + S", "Switch to workspace 3", function()
    hl.dispatch(hl.dsp.focus({ workspace = "3" }))
end)
o.bind("SUPER + SHIFT + ALT + V", "Switch to workspace 6", function()
    hl.dispatch(hl.dsp.focus({ workspace = "6" }))
end)

-- Move the focused window to a workspace: ALT+SHIFT+1..9
-- (replaces the SUPER+SHIFT+1..9 default, unbound below to match the ALT
-- scheme used for switching above).
--
-- These use "code:10".."code:18" rather than "ALT + SHIFT + 1".."9" because
-- with SHIFT held the keysym for the 1 key becomes "!" on most layouts, so a
-- keysym-based bind would not match. Keycodes are layout- and shift-independent,
-- which is why Omarchy's own defaults use the code: form here too.
--
-- Note SUPER+SHIFT+ALT+code:N (move *silently*, without following the window)
-- is left untouched, as is workspace 10.
for workspace = 1, 9 do
    local key = "code:" .. tostring(workspace + 9)

    hl.unbind("SUPER + SHIFT + " .. key)
    o.bind(
        "ALT + SHIFT + " .. key,
        "Move window to workspace " .. workspace,
        hl.dsp.window.move({ workspace = tostring(workspace) })
    )
end

-- Focus window by direction, vim-style: ALT + h/j/k/l.
-- The SUPER + arrow defaults are deliberately kept as well.
--
-- Heads up: a Hyprland bind grabs the key globally, before any app sees it, so
-- these take M-h/M-j/M-k/M-l away from Emacs and readline -- including the
-- custom M-k (custom-move-down-7-lines) in init.el. That is an accepted
-- tradeoff here, the same one ALT+1..9 already makes with digit-argument.
local focus_motions = {
    { key = "H", direction = "l", label = "left" },
    { key = "J", direction = "d", label = "below" },
    { key = "K", direction = "u", label = "above" },
    { key = "L", direction = "r", label = "right" },
}

for _, motion in ipairs(focus_motions) do
    o.bind(
        "ALT + " .. motion.key,
        "Focus on " .. motion.label .. " window",
        hl.dsp.focus({ direction = motion.direction })
    )
end

-- Former workspace (jump back to the previously active one) on CTRL + TAB,
-- replacing the SUPER + CTRL + TAB default.
--
-- Heads up: this grabs Ctrl+Tab globally, so Chromium, VS Code, file managers
-- and friends no longer get their native next-tab. Accepted deliberately --
-- Chromium tab navigation is covered by the CTRL+ALT+Left/Right bindings above.
hl.unbind("SUPER + CTRL + TAB")
o.bind("CTRL + TAB", "Former workspace", hl.dsp.focus({ workspace = "previous" }))

-- Close the focused window on CTRL + Q, replacing the SUPER + W default.
--
-- Heads up, two things this takes globally:
--   * Emacs quoted-insert (C-q), e.g. C-q TAB to insert a literal tab.
--   * Terminal XON flow control -- the Ctrl+Q that resumes output after Ctrl+S.
-- It is also a destructive action on an easy-to-hit chord, right next to
-- Ctrl+W and Ctrl+A. SUPER + Q is free if this proves too twitchy.
hl.unbind("SUPER + W")

-- Chromium gets a macOS-style "hold Ctrl+Q to quit" guard; everywhere else
-- CTRL + Q closes instantly.
--
-- Three binds share CTRL + Q, and exactly one set is enabled at a time (driven
-- by the window.active hook below), so Hyprland's firing order between a plain
-- and a long-press bind on the same key can never matter. If both were live at
-- once, a long hold could plausibly fire the plain bind AND then the long-press
-- one, closing two windows.
--
--   not Chromium -> close_instant only
--   Chromium     -> close_hold + close_swallow
--
-- close_swallow is the important one. With no plain bind enabled, a short
-- CTRL + Q inside Chromium would fall through to Chromium itself, and
-- Chromium's own Ctrl+Q quits the ENTIRE browser -- strictly worse than closing
-- a single window. The no-op consumes the short press so nothing happens.
local close_instant = hl.bind("CTRL + Q", hl.dsp.window.close(), {
    description = "Close window",
})

local close_hold = hl.bind("CTRL + Q", hl.dsp.window.close(), {
    long_press = true,
    description = "Close window (hold Ctrl+Q)",
})

local close_swallow = hl.bind("CTRL + Q", hl.dsp.no_op(), {
    description = "Hold Ctrl+Q to close",
})

local function sync_close_binds()
    local win = hl.get_active_window()
    local chromium = (win ~= nil and win.class == "chromium")

    close_instant:set_enabled(not chromium)
    close_hold:set_enabled(chromium)
    close_swallow:set_enabled(chromium)
end

hl.on("window.active", sync_close_binds)
sync_close_binds()

-- Chromium tab navigation: CTRL+ALT+Left / CTRL+ALT+Right.
--
-- Chromium's own prev/next tab keys are CTRL+Page_Up / CTRL+Page_Down, so these
-- bindings just forward that shortcut to the focused window.
--
-- IMPORTANT: these keys are shared. tmux binds C-M-Left/C-M-Right to
-- previous-window/next-window (tmux_omarchy.conf). A Hyprland bind grabs the
-- key at the compositor, BEFORE any app sees it, so an always-on bind here
-- silently steals the keys from tmux. Checking the focused class inside the
-- handler does not help -- the key is already swallowed by then.
--
-- So the binds are only ENABLED while Chromium is focused. While they are
-- disabled Hyprland does not grab the keys at all, and they pass through to
-- the terminal (and therefore tmux) normally.
--
-- hl.bind is used instead of o.bind because o.bind returns nil, and we need
-- the HL.Keybind handles to call set_enabled on.
--
-- Note the class is lowercase "chromium" (verify with `hyprctl clients`).
local function chromium_tab(key)
    return function()
        hl.dispatch(hl.dsp.send_shortcut({
            mods = "CTRL",
            key = key,
            window = "activewindow",
        }))
    end
end

local chromium_tab_binds = {
    hl.bind("CTRL + ALT + Left", chromium_tab("Page_Up"), {
        description = "Chromium: previous tab",
    }),
    hl.bind("CTRL + ALT + Right", chromium_tab("Page_Down"), {
        description = "Chromium: next tab",
    }),
}

local function sync_chromium_tab_binds()
    local win = hl.get_active_window()
    local focused = (win ~= nil and win.class == "chromium")

    for _, keybind in ipairs(chromium_tab_binds) do
        keybind:set_enabled(focused)
    end
end

hl.on("window.active", sync_chromium_tab_binds)
sync_chromium_tab_binds()

-- CapsLock + N -> Down in Chromium, for list navigation in Google Keep.
-- Chromium reserves Ctrl+N for New Window and never passes it to the page
-- (https://issues.chromium.org/41081444), so the key has to be replaced before
-- Chromium sees it. keyd cannot do it: a control.* binding there would require
-- CapsLock to emit Control_L, which breaks C-SPC in Emacs.
--
-- Enabled only while CapsLock (Control_R) is held and Chromium is focused, so
-- Cmd+N still opens a New Window and C-n is untouched elsewhere. Defaults to
-- disabled, so a missed event costs Keep navigation, never a swallowed C-n.
-- mods = "" sends a bare Down even though Ctrl is physically held.
local keep_down_bind = hl.bind("CTRL + N", function()
    hl.dispatch(hl.dsp.send_shortcut({
        mods = "",
        key = "Down",
        window = "activewindow",
    }))
end, {
    description = "Chromium: move down (CapsLock+N)",
})

local keep_down_enabled = false
local keep_down_chromium = false
keep_down_bind:set_enabled(false)

local function sync_keep_down_bind()
    local want = keep_down_chromium and (hl.is_key_down("Control_R") == true)

    if want ~= keep_down_enabled then
        keep_down_enabled = want
        keep_down_bind:set_enabled(want)
    end
end

-- The focused class is cached rather than queried per keystroke, which this
-- handler runs on.
hl.on("input.keyboard.key", sync_keep_down_bind)

hl.on("window.active", function()
    local win = hl.get_active_window()
    keep_down_chromium = (win ~= nil and win.class == "chromium")
    sync_keep_down_bind()
end)

local initial_win = hl.get_active_window()
keep_down_chromium = (initial_win ~= nil and initial_win.class == "chromium")
sync_keep_down_bind()

-- Omarchy menu on LEFT Ctrl + SPACE (SUPER + SPACE is deliberately kept too).
--
-- Hyprland matches modifiers as a bitmask, so a plain "CTRL + SPACE" bind
-- cannot tell left Ctrl from right Ctrl -- and it would grab the key at the
-- compositor before any app saw it. Right Ctrl + SPACE must keep reaching
-- Emacs as C-SPC (set-mark-command), so an unconditional bind is not an option.
--
-- Instead the bind is only ENABLED while Control_L is held and Control_R is
-- not. While disabled Hyprland does not grab the key at all, so it passes
-- straight through to the focused app (same mechanism as the Chromium binds
-- above).
--
-- hl.is_key_down returns a boolean for the exact keysym names "Control_L" and
-- "Control_R", and nil for unrecognised spellings such as "ctrl_l" -- hence the
-- explicit `== true` / `~= true` comparisons rather than bare truthiness.
--
-- This installs a callback on every key event. It inspects modifier state only
-- and records nothing. It defaults to disabled, so if the event ever fails to
-- fire the failure mode is a menu that does not open, never a swallowed C-SPC.
local omarchy_menu_bind = hl.bind("CTRL + SPACE", hl.dsp.exec_cmd("omarchy-menu toggle"), {
    description = "Omarchy menu (left Ctrl)",
})

local omarchy_menu_enabled = false
omarchy_menu_bind:set_enabled(false)

hl.on("input.keyboard.key", function()
    local left_only = (hl.is_key_down("Control_L") == true)
        and (hl.is_key_down("Control_R") ~= true)

    -- Only touch the bind when the state actually changes, to keep the
    -- per-keystroke cost negligible.
    if left_only ~= omarchy_menu_enabled then
        omarchy_menu_enabled = left_only
        omarchy_menu_bind:set_enabled(left_only)
    end
end)

-- Swap the active window, mirroring the ALT + H/J/K/L focus motions above:
-- ALT moves focus, ALT + SHIFT moves the window itself.
--
-- Omarchy's defaults for this are SUPER + SHIFT + LEFT/RIGHT/UP/DOWN (see
-- $OMARCHY_PATH/default/hypr/bindings/tiling.lua); those are left in place,
-- so both work. Note keyd maps leftcontrol = leftmeta, so the physical Ctrl
-- key emits SUPER -- physical Ctrl+Shift+Arrow therefore also swaps windows.
--
-- CONFLICT: ALT + SHIFT + L is Chromium's "Copy URL" extension shortcut
-- (suggested_key in $OMARCHY_PATH/default/chromium/extensions/copy-url/
-- manifest.json). A Hyprland binding is grabbed by the compositor before
-- Chromium ever sees it, so Copy URL is shadowed while this binding exists.
-- To get it back, remap the extension at chrome://extensions/shortcuts.
-- ALT + SHIFT + D ("Download Video") is untouched.
local swap_motions = {
    { key = "H", direction = "l", label = "left" },
    { key = "J", direction = "d", label = "down" },
    { key = "K", direction = "u", label = "up" },
    { key = "L", direction = "r", label = "right" },
}

for _, motion in ipairs(swap_motions) do
    o.bind(
        "ALT + SHIFT + " .. motion.key,
        "Swap window " .. motion.label,
        hl.dsp.window.swap({ direction = motion.direction })
    )
end

o.bind(
    "SUPER + SHIFT + ALT + D",
    "Open newest download",
    (os.getenv("HOME") or "") .. "/dotfiles/scripts/open_recent_download.sh"
)

-- SUPER + CTRL + C opens the calendar widget instead of the capture menu.
--
-- Default was "omarchy-menu toggle capture" (see
-- $OMARCHY_PATH/default/hypr/bindings/utilities.lua). The capture menu is still
-- reachable from the Omarchy menu, and PRINT / ALT + PRINT still take
-- screenshots and screenrecordings directly.
--
-- omarchy.clock is the bar's clock/calendar dropdown. It stays bound to its
-- default SUPER + CTRL + ALT + D as well, so both keys open it.
hl.unbind("SUPER + CTRL + C")
o.bind("SUPER + CTRL + C", "Calendar", "omarchy-shell shell toggle omarchy.clock")

-- Fine-grained horizontal resize on ALT + -/= (no SUPER, no SHIFT).
--
-- Defaults were SUPER + ALT + code:20/21 (see
-- $OMARCHY_PATH/default/hypr/bindings/tiling.lua); both are unbound below.
-- The "a lot" (SUPER + CTRL) and full-step (SUPER) variants are untouched.
--
-- NOTE the direction is also flipped from the Omarchy default, which had
-- minus EXPAND and equal SHRINK. Here minus shrinks and equal grows, so the
-- sign matches the key. Resize amounts (x = +/-25) are the stock "a little".
--
-- code:20 / code:21 are the physical -/= keys, which is how Omarchy spells
-- these. Binding the keycode rather than "MINUS"/"EQUAL" is what makes the
-- unshifted "=" work: Hyprland matches the modmask exactly, so ALT + code:21
-- fires on Alt+= and deliberately does NOT fire on Alt+Shift+= (Alt plus).
--
-- keyd is not involved: it only rewrites chords that go through the [cmd]
-- layer (leftmeta) and plain ALT is passed straight through.
--
-- CONFLICT: a Hyprland bind grabs the key at the compositor before any app
-- sees it, so this shadows Emacs' M-- (negative-argument) and M-=
-- (count-words-region) everywhere, plus the equivalent Alt+-/Alt+= escape
-- sequences in terminals. Neither is bound in ~/dotfiles/emacs/init.el, so
-- only the stock Emacs behaviour is affected. If that bites, these can be
-- scoped to non-Emacs windows with the same enable/disable-on-focus trick
-- used by the Chromium tab binds above.
hl.unbind("SUPER + ALT + code:20")
hl.unbind("SUPER + ALT + code:21")

o.bind(
    "ALT + code:20",
    "Shrink window left a little",
    hl.dsp.window.resize({ x = 25, y = 0, relative = true })
)
o.bind(
    "ALT + code:21",
    "Expand window left a little",
    hl.dsp.window.resize({ x = -25, y = 0, relative = true })
)

-- Toggle the microphone on SUPER + ALT + M.
--
-- Omarchy binds this to XF86AudioMicMute by default (see
-- $OMARCHY_PATH/default/hypr/bindings/media.lua), but this MacBook's keyboard
-- has no mic-mute key, so there was no way to do it from the keyboard at all.
--
-- omarchy-audio-input-mute wraps `wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle`
-- and additionally drives the OSD and the keyboard mute LED, so prefer it over
-- calling wpctl directly.
--
-- M was the obvious letter but every easy chord was taken: SUPER + M is
-- minimize, SUPER + SHIFT + M is Music and SUPER + SHIFT + ALT + M is Music
-- TUI. SUPER + ALT + M was free. Note keyd maps leftcontrol = leftmeta, so
-- this is physical Ctrl + Alt + M -- a one-hand chord, and SUPER-prefixed so
-- it shadows nothing in Emacs (plain ALT + M would have taken M-m,
-- back-to-indentation).
o.bind("SUPER + ALT + M", "Mute microphone", "omarchy-audio-input-mute")
o.bind("SUPER + W", "Weather", { panel = "omarchy.weather" })

-- Omarchy's default here is notifications.act, which presses a card's lone
-- action (e.g. Snooze) instead of dismissing it.
o.rebind("SUPER + comma", "Dismiss notification", { ipc = "notifications.dismissOne" })
