#!/usr/bin/env python3
# Run superfile with full-resolution (kitty graphics) image previews inside tmux.
#
# superfile only enables kitty graphics when TERM/TERM_PROGRAM name a known
# terminal, and tmux hides those. It also emits the graphics commands raw, which
# tmux swallows. superfile places images with kitty unicode placeholders, which
# tmux already handles as ordinary text, so the only missing piece is wrapping
# each `ESC _G ... ESC \` command in tmux's DCS passthrough. This script runs spf
# in a pty, does that wrapping, and forwards everything else untouched.
#
# Requires `set -g allow-passthrough on` in tmux. Outside tmux, or when the
# attached client isn't a kitty-graphics terminal, it just execs spf.

import fcntl
import os
import pty
import select
import signal
import subprocess
import sys
import termios
import tty

KITTY_CLIENTS = ("ghostty", "kitty", "wezterm")
APC_START = b"\x1b_G"
ST = b"\x1b\\"


def attached_client_supports_kitty():
    try:
        name = subprocess.run(
            ["tmux", "display-message", "-p", "#{client_termname} #{client_termtype}"],
            capture_output=True, text=True, timeout=2,
        ).stdout.lower()
    except (OSError, subprocess.SubprocessError):
        return False
    return any(term in name for term in KITTY_CLIENTS)


def wrap(apc):
    return b"\x1bPtmux;" + apc.replace(b"\x1b", b"\x1b\x1b") + ST


class Rewriter:
    def __init__(self):
        self.pending = b""

    def feed(self, data):
        data = self.pending + data
        self.pending = b""
        out = bytearray()
        pos = 0
        while True:
            start = data.find(APC_START, pos)
            if start == -1:
                tail = data[pos:]
                # Hold back a trailing partial "ESC _G" so it isn't split across reads.
                keep = next((n for n in (2, 1) if APC_START.startswith(tail[-n:])), 0) if tail else 0
                out += tail[: len(tail) - keep]
                self.pending = tail[len(tail) - keep:]
                break
            out += data[pos:start]
            end = data.find(ST, start + len(APC_START))
            if end == -1:
                self.pending = data[start:]
                break
            out += wrap(data[start:end + len(ST)])
            pos = end + len(ST)
        return bytes(out)


def write_all(fd, data):
    view = memoryview(data)
    while view:
        view = view[os.write(fd, view):]


def copy_winsize(src_fd, dst_fd):
    try:
        size = fcntl.ioctl(src_fd, termios.TIOCGWINSZ, b"\0" * 8)
        fcntl.ioctl(dst_fd, termios.TIOCSWINSZ, size)
    except OSError:
        pass


def main():
    args = ["spf", *sys.argv[1:]]
    if not os.environ.get("TMUX") or not sys.stdin.isatty() or not attached_client_supports_kitty():
        os.execvp(args[0], args)

    pid, master = pty.fork()
    if pid == 0:
        os.environ["TERM_PROGRAM"] = "ghostty"
        os.execvp(args[0], args)

    stdin, stdout = sys.stdin.fileno(), sys.stdout.fileno()
    copy_winsize(stdin, master)
    signal.signal(signal.SIGWINCH, lambda *_: copy_winsize(stdin, master))

    saved = termios.tcgetattr(stdin)
    tty.setraw(stdin)
    rewriter = Rewriter()
    try:
        while True:
            try:
                ready, _, _ = select.select([master, stdin], [], [])
            except InterruptedError:
                continue
            if master in ready:
                try:
                    data = os.read(master, 65536)
                except OSError:
                    break
                if not data:
                    break
                write_all(stdout, rewriter.feed(data))
            if stdin in ready:
                data = os.read(stdin, 65536)
                if not data:
                    break
                write_all(master, data)
    finally:
        termios.tcsetattr(stdin, termios.TCSAFLUSH, saved)

    _, status = os.waitpid(pid, 0)
    sys.exit(os.waitstatus_to_exitcode(status))


if __name__ == "__main__":
    main()
