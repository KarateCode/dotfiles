-- Keep only your personal input overrides here. Uncommented settings below
-- replace Omarchy's defaults.

-- Keyboard layout and options.
-- See https://wiki.hypr.land/Configuring/Basics/Variables/#input
hl.config({
   input = {
--     -- Use multiple keyboard layouts and switch between them with Left Alt + Right Alt.
       kb_layout = "us",
--
--     -- Hovering a window no longer focuses it. Focus changes on click, or
--     -- from the keyboard (ALT + H/J/K/L, SUPER + arrows, ALT + TAB).
--     -- Omarchy's default is 1, plain focus-follows-mouse.
       follow_mouse = 0,
--
--     -- Toggling a window between tiled and floating (SUPER + T) would
--     -- otherwise hand focus to whatever happens to sit under the cursor.
       float_switch_override_focus = 0,
--     kb_options = "compose:caps,shift:both_capslock_cancel,grp:alts_toggle",
--
--     -- Use a specific keyboard variant if needed (e.g. intl for international keyboards).
--     kb_variant = "intl",
--
       repeat_delay = 250,
       repeat_rate = 40,
--
--     -- Start with numlock on by default.
--     numlock_by_default = true,
--
--     -- Adjust sensitivity for mouse/trackpad (default: 0, range -1.0 to 1.0).
       sensitivity = -0.2,
--
--     -- Turn off mouse acceleration (default: adaptive).
--     accel_profile = "flat",
--
     touchpad = {
--       -- Use natural (inverse) scrolling.
       natural_scroll = true,
--
--       -- Use two-finger clicks for right-click instead of lower-right corner.
--       clickfinger_behavior = true,
--
--       -- Control the speed of your scrolling.
--       scroll_factor = 0.4,
--
--       -- Enable the touchpad while typing.
       disable_while_typing = true,
       tap_to_click = true,
       clickfinger_behavior = true,
--
--       -- Left-click-and-drag with three fingers.
--       drag_3fg = 1,
     },
   },
})

hl.config({
  misc = {
    mouse_move_focuses_monitor = false,
  },
})

-- App-specific touchpad scroll speeds.
-- o.window("(Alacritty|kitty|foot)", { scroll_touchpad = 1.5 })
-- o.window("com.mitchellh.ghostty", { scroll_touchpad = 0.2 })

-- Enable touchpad gestures for changing workspaces.
-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Gestures/
-- hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

-- Enable touchpad gestures for moving focus (helpful on scrolling layout).
-- hl.gesture({ fingers = 3, direction = "left", action = function() hl.dispatch(hl.dsp.focus({ direction = "l" })) end })
-- hl.gesture({ fingers = 3, direction = "right", action = function() hl.dispatch(hl.dsp.focus({ direction = "r" })) end })
