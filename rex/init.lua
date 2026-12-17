-- Migrated from tmux, Herdr and Ghostty.

-- Emacs keys, mirroring the text: keybinds in ghostty/config_macos. Writes the
-- escape sequence that init.el decodes (input-decode-map) to the focused terminal.
-- Several of these replace Rex defaults (cmd+c copy, cmd+d split right,
-- shift+cmd+enter zoom, alt+cmd+up/down pane focus), same as in Ghostty.
local function send_text(data)
  return function(ctx)
    rex.block.call("com.superlogical.terminal", "write", {
      block_id = ctx.block_id,
      data = data,
    })
    return true
  end
end

rex.bind("cmd+z", send_text("\27[108;9z"))                 -- [cmd-z]
rex.bind("shift+cmd+z", send_text("\27[109;9z"))           -- [cmd-shift-z]
rex.bind("cmd+d", send_text("\27[110;9z"))                 -- [cmd-d]
rex.bind("cmd+enter", send_text("\27[111;9z"))             -- [cmd-enter] -> insert-line
rex.bind("shift+cmd+enter", send_text("\27[111;10z"))      -- [cmd-shift-enter] -> insert-line-above
rex.bind("shift+cmd+f", send_text("\27[113;9z"))           -- [cmd-shift-f]
rex.bind("cmd+j", send_text("\27[114;9z"))                 -- [cmd-j]
rex.bind("alt+cmd+up", send_text("\27[115;9z"))            -- [cmd-ctrl-up]
rex.bind("alt+cmd+down", send_text("\27[116;9z"))          -- [cmd-ctrl-down]
rex.bind("ctrl+shift+backspace", send_text("\27[117;9z"))  -- [C-S-backspace]
rex.bind("cmd+c", send_text("\27[118;9z"))                 -- [cmd-c]
rex.bind("cmd+s", send_text("\27[119;9z"))                 -- [cmd-s]
rex.bind("cmd+x", send_text("\27[120;9z"))                 -- [cmd-x]
rex.bind("ctrl+,", send_text("\27[121;9z"))
rex.bind("cmd+e", send_text("\27[122;9z"))                 -- [cmd-e]
rex.bind("cmd+l", send_text("\27[123;9z"))

-- New shell in a floating pane centered in the window (42% wide x 70% tall), starting in
-- the focused terminal's directory when it has reported one.
rex.action{
  name  = "float_centered_shell",
  title = "New Centered Floating Pane",
  run   = function(ctx)
    local options = {}
    if ctx.block_id then
      local pwd = rex.block.call("com.superlogical.terminal", "pwd", {
        block_id = ctx.block_id,
      })
      if pwd and pwd.pwd then
        options.cwd = pwd.pwd
      end
    end
    local _, err = rex.session.new_layer{
      bounds = { 0.29, 0.15, 0.42, 0.7 },
      layout = rex.layout.block{
        flavor  = "com.superlogical.terminal.shell",
        options = options,
      },
      focus  = true,
    }
    if err then
      rex.log("error", "float_centered_shell: " .. tostring(err))
    end
  end,
}
rex.bind("alt+cmd+n", "float_centered_shell")

-- Like tmux's `prefix C-r`: enter copy mode and start a backward search.
rex.action{
  name  = "copy_mode_search_backward",
  title = "Copy Mode: Search Backward",
  run   = function()
    rex.client.queue("pane.copy_mode.enter")
    rex.client.queue("pane.copy_mode.search", { direction = "backward" })
  end,
}
rex.bind("ctrl+a>ctrl+r", "copy_mode_search_backward")

-- Like tmux's M-v: full-screen programs (emacs) get M-v as usual; anywhere else,
-- enter copy mode and scroll up half a page.
rex.action{
  name  = "copy_mode_half_page_up",
  title = "Copy Mode: Half Page Up",
  run   = function(ctx)
    local terminal = "com.superlogical.terminal"
    local modes = rex.block.call(terminal, "modes", { block_id = ctx.block_id })
    if modes and modes.screen == "alternate" then
      rex.block.call(terminal, "write", { block_id = ctx.block_id, data = "\27v" })
      return
    end
    rex.client.queue("pane.copy_mode.enter")
    rex.client.queue("pane.copy_mode.move", { to = "half_page_up" })
  end,
}
rex.bind("alt+v", "copy_mode_half_page_up")

-- Copy mode keys (the "copy" mode). search_again is relative to the last
-- search's direction, which is backward when started with ctrl+a>ctrl+r.
rex.bind("copy/ctrl+g", "pane.copy_mode.exit")
rex.bind("copy/ctrl+space", "pane.copy_mode.select", { mode = "char" })
rex.bind("copy/ctrl+w", "pane.copy_mode.yank")
rex.bind("copy/ctrl+k", "pane.copy_mode.copy_to_line_end")
rex.bind("copy/ctrl+n", "pane.copy_mode.move", { to = "down" })
rex.bind("copy/ctrl+p", "pane.copy_mode.move", { to = "up" })
rex.bind("copy/ctrl+f", "pane.copy_mode.move", { to = "right" })
rex.bind("copy/ctrl+b", "pane.copy_mode.move", { to = "left" })
rex.bind("copy/alt+f", "pane.copy_mode.move", { to = "word_end" })
rex.bind("copy/alt+b", "pane.copy_mode.move", { to = "word_backward" })
rex.bind("copy/alt+v", "pane.copy_mode.move", { to = "half_page_up" })
rex.bind("copy/ctrl+v", "pane.copy_mode.move", { to = "half_page_down" })
rex.bind("copy/ctrl+e", "pane.copy_mode.move", { to = "line_end" })
-- ctrl+a is the prefix, so start-of-line is ctrl+a ctrl+a, like send-prefix in tmux.
-- (It pops Rex's "copy" bindings panel, which is harmless; binding plain ctrl+a
-- instead would lose the prefix commands while in copy mode.)
rex.bind("copy/ctrl+a>ctrl+a", "pane.copy_mode.move", { to = "line_start" })
rex.bind("copy/ctrl+r", "pane.copy_mode.search_again", { direction = "same" })
rex.bind("copy/ctrl+s", "pane.copy_mode.search_again", { direction = "opposite" })

-- Pass ctrl+shift+up/down through to emacs (move line) instead of moving tabs
rex.unbind("ctrl+shift+up")
rex.unbind("ctrl+shift+down")

-- cmd+k clears the terminal; the session picker moves to shift+cmd+k
rex.bind("cmd+k", "com.superlogical.terminal.clear")
rex.bind("shift+cmd+k", "session.switch")

-- tmux (~/.config/tmux/tmux.conf)
rex.bind("ctrl+a>ctrl+a", "pane.send_key", { key = "ctrl+a" })
rex.bind("ctrl+left", "pane.focus", { direction = "left" })
rex.bind("ctrl+right", "pane.focus", { direction = "right" })
rex.bind("ctrl+up", "pane.focus", { direction = "up" })
rex.bind("ctrl+down", "pane.focus", { direction = "down" })
rex.bind("ctrl+a>ctrl+h", "pane.focus", { direction = "left" })
rex.bind("ctrl+a>ctrl+l", "pane.focus", { direction = "right" })
rex.bind("ctrl+a>ctrl+k", "pane.focus", { direction = "up" })
rex.bind("ctrl+a>ctrl+j", "pane.focus", { direction = "down" })
rex.bind("ctrl+a>-", "pane.split", { direction = "down" })
rex.bind("ctrl+a>\\", "pane.split", { direction = "right" })
rex.bind("ctrl+a>alt+s", "pane.send_key", { key = "alt+s" })
rex.bind("ctrl+a>q", "client.config.reload")
rex.bind("ctrl+a>r", "client.tab.rename")
rex.bind("ctrl+a>,", "client.tab.rename")
rex.bind("ctrl+a>c", "client.tab.new")
rex.bind("ctrl+a>k", "client.tab.close")
rex.bind("ctrl+a>z", "pane.zoom")
rex.bind("ctrl+a>[", "pane.copy_mode.enter")
rex.bind("ctrl+shift+j", "pane.resize", { direction = "left", amount = 2 })
rex.bind("ctrl+shift+l", "pane.resize", { direction = "right", amount = 2 })
rex.bind("ctrl+shift+y", "pane.resize", { direction = "up", amount = 2 })
rex.bind("ctrl+shift+,", "pane.resize", { direction = "down", amount = 2 })
rex.bind("alt+1", "client.tab.goto", { index = 1 })
rex.bind("alt+2", "client.tab.goto", { index = 2 })
rex.bind("alt+3", "client.tab.goto", { index = 3 })
rex.bind("alt+4", "client.tab.goto", { index = 4 })
rex.bind("alt+5", "client.tab.goto", { index = 5 })
rex.bind("alt+6", "client.tab.goto", { index = 6 })
rex.bind("alt+7", "client.tab.goto", { index = 7 })
rex.bind("alt+8", "client.tab.goto", { index = 8 })
rex.bind("alt+9", "client.tab.goto", { index = 9 })
rex.bind("ctrl+a>s", "session.switch")
-- Go to Anything; with the experimental New Quick Switcher on, it lists every
-- session, pane and process -- the closest thing to tmux's choose-tree
rex.bind("ctrl+a>w", "pane.go_to")
rex.bind("ctrl+a>shift+r", "session.rename")
rex.bind("ctrl+a>shift+c", "session.new")
rex.bind("ctrl+a>shift+k", "session.close")
rex.bind("ctrl+a>ctrl+p", "session.previous")
rex.bind("ctrl+a>ctrl+n", "session.next")

-- Herdr (~/.config/herdr/config.toml)
rex.bind("f2", "client.tab.previous")
rex.bind("f3", "client.tab.next")
rex.bind("ctrl+a>ctrl+x", "client.tab.close")

rex.bind("alt+cmd+left", "client.tab.previous")
rex.bind("alt+cmd+right", "client.tab.next")

-- Ghostty (~/Library/Application Support/com.mitchellh.ghostty/config)
rex.bind("shift+cmd+v", "pane.paste")
rex.bind("pageup", "pane.send_key", { key = "pageup" })
rex.bind("pagedown", "pane.send_key", { key = "pagedown" })
rex.bind("shift+home", "client.scroll.top")
rex.bind("shift+end", "client.scroll.bottom")
rex.bind("home", "pane.send_key", { key = "home" })
rex.bind("end", "pane.send_key", { key = "end" })
rex.bind("cmd+r", "client.config.reload")
