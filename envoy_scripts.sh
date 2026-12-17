# envoy_scripts.sh -- Envoy work functions for bash/zsh.
#
# The shell-side counterpart to nushell/envoy_scripts.nu. This is a separate
# file from alias.sh on purpose: alias.sh is 122 lines of pure one-line
# aliases, and these are multi-line functions with error handling.
#
# Sourced from zsh/zshrc_omarchy. Everything here is written to run under
# BOTH bash and zsh, so bash/bashrc_omarchy can source it too if you ever want
# to retire its private copy of select_env (see the note on select_env below).
#
# Directory listings go through `find` rather than a `*/` glob. That is not
# style: zsh's default `nomatch` makes an unmatched glob a fatal error that
# ABORTS THE WHOLE FUNCTION, where bash would just pass the pattern through
# literally. An empty envoy-web__worktrees/ would kill symEnvoyWeb outright.
#     zsh -c 'f(){ for d in /empty/*/; do :; done; echo reached; }; f'
#     -> f: no matches found: /empty/*/     ("reached" never prints)

ENVOY_CODE="${ENVOY_CODE:-$HOME/code}"
ENVOY_WEB="${ENVOY_WEB:-$ENVOY_CODE/envoy-web}"
ENVOY_WEB_BASE="${ENVOY_WEB_BASE:-$ENVOY_CODE/envoy-web-base}"
ENVOY_WORKTREES="${ENVOY_WORKTREES:-$ENVOY_CODE/envoy-web__worktrees}"
ENVOY_TOOLS="${ENVOY_TOOLS:-$ENVOY_CODE/tools-and-infrastructure}"
ENVOY_ENV_DIR="${ENVOY_ENV_DIR:-$ENVOY_TOOLS/scripts/developer/environments}"

# Name of the backend window (tmux) / tab (Rex). startBackEnd creates it,
# bounceEnv finds it again -- in the current session first, then in any session.
# The session itself is never renamed, so names set by `workmux add` survive.
ENVOY_BE_WINDOW="${ENVOY_BE_WINDOW:-BE}"

# --- select_env ----------------------------------------------------------
# This HAS to live somewhere zsh can see it. bash/bashrc_omarchy defines its
# own copy, but that never reaches zsh: ~/.bashrc ends with `exec zsh`, and
# functions are shell state rather than environment, so they are dropped by
# the handoff (the same reason zshrc_omarchy re-sources Omarchy's alias and
# function files). Before this file existed, `select_env` was undefined in
# zsh -- which also silently broke the `se` alias in alias.sh, since it calls
# select_env after the fzf pick.
#
# select_env_menu.sh prints `export ...` lines on stdout; eval is what
# actually applies them to the CURRENT shell, so this must be a function and
# can never be a script.
select_env() {
    eval "$("$ENVOY_TOOLS/scripts/developer/select_env_menu.sh" "$1")"
}

# --- shared helpers ------------------------------------------------------

# Complain about anything missing before we start creating panes. Doing this
# up front avoids the worst failure mode: a window gets built, then the
# commands inside it die and you are left cleaning up half a layout.
_envoy_check() {
    local missing=0 cmd
    for cmd in "$@"; do
        if ! command -v "$cmd" >/dev/null 2>&1; then
            printf 'envoy: required command not found: %s\n' "$cmd" >&2
            missing=1
        fi
    done

    # ~/code/envoy-web is a SYMLINK that symEnvoyWeb repoints at either
    # envoy-web-base or a worktree under envoy-web__worktrees. It is
    # legitimately absent until you have pointed it somewhere.
    if [ ! -d "$ENVOY_WEB" ]; then
        printf 'envoy: %s does not exist.\n' "$ENVOY_WEB" >&2
        printf '  It is a symlink managed by symEnvoyWeb -- run that first.\n' >&2
        missing=1
    fi
    return $missing
}

# Bare environment names, one per line, with the .sh stripped for display.
# Stripping is safe: no env filename is a substring of another (checked across
# all 39), so select_env_menu.sh's partial matching resolves each uniquely and
# never hits its "Multiple matches" error.
_envoy_env_list() {
    find "$ENVOY_ENV_DIR" -mindepth 1 -maxdepth 1 -name '*.sh' -type f 2>/dev/null \
        | sed -e 's|.*/||' -e 's|\.sh$||' \
        | sort
}

_envoy_pick_env() {
    local env_name
    env_name=$(_envoy_env_list | fzf --prompt='env> ' --height=40% --reverse)
    if [ -z "$env_name" ]; then
        printf 'No environment selected\n' >&2
        return 1
    fi
    printf '%s\n' "$env_name"
}

# --- startBackEnd --------------------------------------------------------
# Pick an environment with fzf, then build the backend window:
#
#     +---------------+---------------+
#     |               |   frontend    |
#     |    server     +---------------+
#     |               |    shell      |
#     +---------------+---------------+
#
# The nushell version shells out to `tmuxinator backend --append <env>`, but
# tmuxinator is a Ruby gem and is NOT installed on this box, so that path
# would just fail. The three panes below are built directly with tmux instead,
# reproducing tmuxinator/backend.yml (including its roughly 36/64 vertical
# split) with no Ruby dependency.
#
# Panes are addressed by tmux PANE ID (%12) rather than by index. Index-based
# targets like BE.1 depend on `pane-base-index 1` from tmux_omarchy.conf and
# silently target the wrong pane if that ever changes. Creation order still
# lines up with what bounceEnv expects -- server=.1, frontend=.2, shell=.3 --
# because tmux numbers panes left-to-right, top-to-bottom.
startBackEnd() {
    local env_name server frontend shell

    # tmux first: tmux running inside Rex sets both $TMUX and $REX_BLOCK.
    if [ -z "${TMUX:-}" ] && [ -n "${REX_BLOCK:-}" ]; then
        _startBackEnd_rex
        return
    fi
    if [ -z "${TMUX:-}" ]; then
        printf 'startBackEnd must be run from inside tmux or Rex\n' >&2
        return 1
    fi
    _envoy_check tmux fzf || return 1
    env_name=$(_envoy_pick_env) || return 1

    printf 'Starting backend with environment: %s\n' "$env_name"

    server=$(tmux new-window -P -F '#{pane_id}' -n "$ENVOY_BE_WINDOW" -c "$ENVOY_WEB") || return 1
    frontend=$(tmux split-window -P -F '#{pane_id}' -h -c "$ENVOY_WEB" -t "$server") || return 1
    shell=$(tmux split-window -P -F '#{pane_id}' -v -l '64%' -c "$ENVOY_WEB" -t "$frontend") || return 1

    tmux select-pane -t "$server"   -T server
    tmux select-pane -t "$frontend" -T frontend
    tmux select-pane -t "$shell"    -T shell

    tmux send-keys -t "$server"   "select_env $env_name; ./server/bin/run-dev-server" C-m
    tmux send-keys -t "$frontend" "select_env $env_name; npm run gulp -- --live-reload" C-m
    tmux send-keys -t "$shell"    "select_env $env_name" C-m

    tmux select-pane -t "$shell"
}

# --- Rex versions of startBackEnd / bounceEnv -----------------------------
# Same layout and names as the tmux path, built with the rex CLI. Rex "tab" =
# tmux window, Rex "block" = tmux pane. Blocks get the labels server/frontend/
# shell, which is what bounceEnv looks them up by (Rex labels every block
# "shell" by default, so lookups are confined to the BE tab).

# Type a command into a Rex block and press Return.
_envoy_rex_run() {
    rex send -b "$1" "$2" && rex send-key -b "$1" enter
}

_startBackEnd_rex() {
    local env_name created window_id server frontend shell session_id

    _envoy_check rex fzf jq || return 1
    env_name=$(_envoy_pick_env) || return 1

    printf 'Starting backend with environment: %s\n' "$env_name"

    created=$(rex window new "$ENVOY_BE_WINDOW" -c "$ENVOY_WEB" --json) || return 1
    window_id=$(printf '%s' "$created" | jq -er '.window_id') || return 1
    server=$(printf '%s' "$created" | jq -er '.block_ids[0]') || return 1
    rex api call -s "$server" session.set_block_label \
        "$(jq -nc --arg b "$server" '{block_id: $b, label: "server"}')" >/dev/null

    frontend=$(rex split -b "$server" --split=right -c "$ENVOY_WEB" --label frontend \
        --focus=false --json | jq -er '.block_ids[0]') || return 1
    # --ratio is the NEW block's share, matching tmux's `split-window -l 64%`.
    shell=$(rex split -b "$frontend" --split=below --ratio 64 -c "$ENVOY_WEB" --label shell \
        --focus=false --json | jq -er '.block_ids[0]') || return 1

    _envoy_rex_run "$server"   "select_env $env_name; ./server/bin/run-dev-server"
    _envoy_rex_run "$frontend" "select_env $env_name; npm run gulp -- --live-reload"
    _envoy_rex_run "$shell"    "select_env $env_name"

    rex focus "$shell" >/dev/null 2>&1

    # The BE tab is already active on the server; make the Mac app show it too.
    # That's a client action, so it needs Remote Control on in the app.
    session_id=$(rex whoami --json | jq -r '.session_id // empty')
    if [ -z "$session_id" ] ||
       ! rex do session.select session_id="$session_id" window_id="$window_id" >/dev/null 2>&1; then
        printf "startBackEnd: couldn't switch the Rex app to '%s' (is Remote Control on?)\n" \
            "$ENVOY_BE_WINDOW" >&2
    fi
}

# Print "<server> <frontend> <shell>" block ids from the first BE tab that has
# all three labels -- current session first, then every other session -- or fail.
_envoy_rex_be_blocks() {
    local current sid
    current=$(rex whoami --json 2>/dev/null | jq -r '.session_id // empty')
    for sid in $current $(rex ls --json 2>/dev/null | jq -r --arg c "$current" \
                            '.. | objects | select(has("session_id")) | .session_id | select(. != $c)' \
                          | awk '!seen[$0]++'); do
        rex session inspect "$sid" --json 2>/dev/null | jq -er --arg w "$ENVOY_BE_WINDOW" '
            first(.windows[] | select(.label == $w)
                  | [.layers[].blocks[]] as $b
                  | [ "server", "frontend", "shell" ]
                  | map(. as $l | first($b[] | select(.label == $l) | .block_id) // empty)
                  | select(length == 3) | join(" "))' && return 0
    done
    return 1
}

_bounceEnv_rex() {
    local selected="$1" found server frontend shell b

    if ! found=$(_envoy_rex_be_blocks); then
        printf "Error: no '%s' tab with server/frontend/shell panes in any Rex session.\n" \
            "$ENVOY_BE_WINDOW" >&2
        printf "  Run 'startBackEnd' first to create the backend panes.\n" >&2
        return 1
    fi
    server=${found%% *}; shell=${found##* }
    frontend=${found#* }; frontend=${frontend%% *}

    printf 'Switching to: %s\n' "$selected"

    rex send-key -b "$server"   ctrl+c
    rex send-key -b "$frontend" ctrl+c

    for b in "$server" "$frontend" "$shell"; do
        _envoy_rex_run "$b" "cd $ENVOY_WEB"
        _envoy_rex_run "$b" "select_env $selected"
    done

    # Same shared pause as the tmux path: let select_env finish exporting.
    sleep 1

    _envoy_rex_run "$server"   './server/bin/run-dev-server'
    _envoy_rex_run "$frontend" 'npm run gulp -- --live-reload'
}

# --- bounceEnv -----------------------------------------------------------
# Repoint an already-running backend at a different environment: interrupt the
# dev server and gulp, re-source the env in all three panes, relaunch.
#
# Resolve one backend pane. Prefers the pane TITLE that startBackEnd sets,
# which survives the panes being reordered or resized, and falls back to the
# positional index for windows built before titles existed (or by tmuxinator).
# Both a pane id (%12) and an index target (@7.1) are valid `tmux -t`
# arguments, so callers do not care which came back. $3 is the BE window id.
_envoy_be_pane() {
    local id
    id=$(tmux list-panes -t "$3" \
            -f "#{==:#{pane_title},$1}" -F '#{pane_id}' 2>/dev/null | head -1)
    if [ -n "$id" ]; then
        printf '%s\n' "$id"
    else
        printf '%s.%s\n' "$3" "$2"
    fi
}

# Window id (@7) of the BE window: current session first, then any session.
_envoy_be_window() {
    { tmux list-windows    -F '#{window_id} #{window_name}' 2>/dev/null
      tmux list-windows -a -F '#{window_id} #{window_name}' 2>/dev/null
    } | awk -v w="$ENVOY_BE_WINDOW" '{ id = $1; sub(/^[^ ]+ /, "") } $0 == w { print id; exit }'
}

bounceEnv() {
    local selected="$1" server frontend shell be_window rex_mode=0

    if [ -z "${TMUX:-}" ] && [ -n "${REX_BLOCK:-}" ]; then
        rex_mode=1
        _envoy_check rex fzf jq || return 1
    elif [ -z "${TMUX:-}" ]; then
        printf 'bounceEnv must be run from inside tmux or Rex\n' >&2
        return 1
    else
        _envoy_check tmux fzf || return 1
    fi

    if [ -n "$selected" ]; then
        # Validate an explicitly passed name up front. Without this a typo is
        # sent straight into three panes as `select_env <typo>`, where it fails
        # three times over and leaves the backend half-bounced.
        if ! _envoy_env_list | grep -qxF -- "$selected"; then
            printf "Error: '%s' is not a valid environment\n" "$selected" >&2
            printf 'Available environments:\n' >&2
            _envoy_env_list | sed 's/^/  /' >&2
            return 1
        fi
    else
        selected=$(_envoy_pick_env) || return 1
    fi

    if [ "$rex_mode" = 1 ]; then
        _bounceEnv_rex "$selected"
        return
    fi

    # The nushell tmux path sends keys blind; only its herdr path checks first.
    # Without this you get three opaque "can't find window" errors from tmux.
    be_window=$(_envoy_be_window)
    if [ -z "$be_window" ]; then
        printf "Error: no '%s' window in any tmux session.\n" "$ENVOY_BE_WINDOW" >&2
        printf "  Run 'startBackEnd' first to create the backend panes.\n" >&2
        return 1
    fi

    server=$(_envoy_be_pane server 1 "$be_window")
    frontend=$(_envoy_be_pane frontend 2 "$be_window")
    shell=$(_envoy_be_pane shell 3 "$be_window")

    printf 'Switching to: %s\n' "$selected"

    # Interrupt the two long-running processes and reset all three panes. The
    # cd matters because the panes may be sitting in a checkout that
    # symEnvoyWeb has since repointed the symlink away from.
    tmux send-keys -t "$server"   C-c
    tmux send-keys -t "$frontend" C-c

    tmux send-keys -t "$server"   "cd $ENVOY_WEB" C-m
    tmux send-keys -t "$frontend" "cd $ENVOY_WEB" C-m
    tmux send-keys -t "$shell"    "cd $ENVOY_WEB" C-m

    tmux send-keys -t "$server"   "select_env $selected" C-m
    tmux send-keys -t "$frontend" "select_env $selected" C-m
    tmux send-keys -t "$shell"    "select_env $selected" C-m

    # One shared pause instead of the nushell version's per-pane `sleep 1sec`,
    # which cost 2s for the same effect: give select_env time to finish
    # exporting before the servers read the environment.
    sleep 1

    tmux send-keys -t "$server"   './server/bin/run-dev-server' C-m
    tmux send-keys -t "$frontend" 'npm run gulp -- --live-reload' C-m
}

# --- symEnvoyWeb ---------------------------------------------------------
# Repoint the ~/code/envoy-web symlink at either the main checkout
# (envoy-web-base) or one of the worktrees under envoy-web__worktrees/. It
# deliberately leaves the current directory alone: some scripts misbehave when
# started from a path that goes through a symlink. Everything else -- the `e`
# alias, startBackEnd, bounceEnv -- goes through that symlink, so this is what
# decides which checkout they all act on.
symEnvoyWeb() {
    local selected target
    local yellow="" red="" green="" cyan="" reset=""
    if [ -t 1 ]; then
        yellow=$'\033[33m'; red=$'\033[31m'; green=$'\033[32m'
        cyan=$'\033[36m';   reset=$'\033[0m'
    fi

    if ! command -v fzf >/dev/null 2>&1; then
        printf '%ssymEnvoyWeb: fzf not found%s\n' "$red" "$reset" >&2
        return 1
    fi
    if [ ! -d "$ENVOY_WEB_BASE" ]; then
        printf '%sError:%s %s not found\n' "$red" "$reset" "$ENVOY_WEB_BASE" >&2
        return 1
    fi

    # Candidates: the main repo first, then every worktree directory.
    # -type d (not -L) intentionally skips symlinks, matching the nushell
    # version's `where type == "dir"`.
    selected=$(
        {
            printf 'envoy-web-base\n'
            find "$ENVOY_WORKTREES" -mindepth 1 -maxdepth 1 -type d 2>/dev/null \
                | sed 's|.*/||' | sort
        } | fzf --prompt='envoy-web> ' --height=40% --reverse
    )

    if [ -z "$selected" ]; then
        printf '%sNo folder selected%s\n' "$yellow" "$reset" >&2
        return 1
    fi

    if [ "$selected" = "envoy-web-base" ]; then
        target="$ENVOY_WEB_BASE"
    else
        target="$ENVOY_WORKTREES/$selected"
    fi

    if [ ! -d "$target" ]; then
        printf '%sError:%s target is not a directory: %s\n' "$red" "$reset" "$target" >&2
        return 1
    fi

    # -L is tested BEFORE -e, and that ordering is the whole point. -e (and
    # nushell's `path exists`) follow the link, so both report FALSE for a
    # symlink whose target is gone -- exactly what you get after deleting a
    # worktree that envoy-web still points at. The nushell version therefore
    # falls into its "creating new one" branch and then dies on
    #   ln: failed to create symbolic link: File exists
    # because the link itself is very much still there. -L asks about the link
    # rather than the target, so a dangling link is cleaned up correctly.
    if [ -L "$ENVOY_WEB" ]; then
        rm "$ENVOY_WEB" || return 1
        printf '%sRemoved old symlink:%s %s\n' "$yellow" "$reset" "$ENVOY_WEB"
    elif [ -e "$ENVOY_WEB" ]; then
        printf '%sError:%s %s exists but is not a symlink. Aborting.\n' \
            "$red" "$reset" "$ENVOY_WEB" >&2
        return 1
    else
        printf '%sNo existing symlink at %s, creating new one...%s\n' \
            "$cyan" "$ENVOY_WEB" "$reset"
    fi

    ln -s "$target" "$ENVOY_WEB" || return 1
    printf '%sCreated symlink:%s %s -> %s%s%s\n' \
        "$green" "$reset" "$ENVOY_WEB" "$cyan" "$target" "$reset"
}

# --- clientPatchJobRunner ------------------------------------------------
# Point every Client in the local $NAMING_PREFIX database at the local
# checkout so background-job-runner works locally: read integration files from
# ~/code/envoy-web and leave them in place instead of moving them.
clientPatchJobRunner() {
    local yellow="" red="" green="" reset=""
    if [ -t 1 ]; then
        yellow=$'\033[33m'; red=$'\033[31m'; green=$'\033[32m'; reset=$'\033[0m'
    fi

    if [ -z "${NAMING_PREFIX:-}" ]; then
        printf '%sError:%s NAMING_PREFIX not set -- run select_env first\n' "$red" "$reset" >&2
        return 1
    fi
    if ! command -v mongosh >/dev/null 2>&1; then
        printf '%sclientPatchJobRunner: mongosh not found%s\n' "$red" "$reset" >&2
        return 1
    fi

    printf '\n%sPatching client records in %s for local runs of background-job-runner...%s\n' \
        "$yellow" "$NAMING_PREFIX" "$reset"
    mongosh "$NAMING_PREFIX" --quiet --eval "
        const r = db.Client.updateMany({}, {\$set: {
            'config.integrationMoveFiles': false,
            'config.integrationSrcPath': '$ENVOY_WEB'
        }});
        print('matched ' + r.matchedCount + ', modified ' + r.modifiedCount);
    " || return 1
    printf '%sDone!%s\n\n' "$green" "$reset"
}

# --- dumpToLocal ---------------------------------------------------------
# Refresh the local copy of the CURRENTLY selected environment's database,
# then check its indexes. Deliberately does not run select_env or bounceEnv:
# pick the env first (se / select_env), and this acts on that.
#
# `ds` is an alias and aliases don't expand inside functions, hence calling
# menu.js through node. $DATABASE_NAME doubles as dump-to-local's env name --
# it restores into a local database named after that env.
#
# check-db-indexes runs from the real checkout path (cd -P), not through the
# ~/code/envoy-web symlink; some scripts misbehave when started via it.
dumpToLocal() {
    local menu="$ENVOY_TOOLS/webdev-tools/menu.js"
    local yellow="" red="" green="" reset=""
    if [ -t 1 ]; then
        yellow=$'\033[33m'; red=$'\033[31m'; green=$'\033[32m'; reset=$'\033[0m'
    fi

    if [ -z "${DATABASE_NAME:-}" ]; then
        printf '%sError:%s DATABASE_NAME not set -- run select_env first\n' "$red" "$reset" >&2
        return 1
    fi
    _envoy_check node npm || return 1

    printf '%sDumping to local: %s%s\n' "$yellow" "$DATABASE_NAME" "$reset"
    node "$menu" dump-to-local "$DATABASE_NAME" || return 1

    printf '\n%sChecking DB indexes...%s\n' "$yellow" "$reset"
    (cd -P "$ENVOY_WEB" && npm run task check-db-indexes) || return 1
    printf '%sDone!%s\n' "$green" "$reset"
}

# --- startFeatureBranch --------------------------------------------------
# The whole "start a ticket" routine in one command: refresh develop in the
# main checkout, run `ds start-feature-branch` to pick a Jira ticket and cut
# the branch, then hand that branch to workmux for its own worktree and tmux
# session. Optionally takes an EP number (`startFeatureBranch EP-1234`), which
# menu.js uses to skip the ticket picker when exactly one ticket matches.
#
# Three things here are not obvious.
#
# `ds` is an ALIAS (alias.sh), and aliases are NOT expanded inside function
# bodies, so this has to invoke menu.js through node itself.
#
# The new branch name is read back with `git rev-parse` instead of from the
# script's output. ds start-feature-branch is interactive -- an fzf ticket
# picker plus inquirer prompts -- so capturing its stdout would starve those
# prompts of the terminal they need. Capturing is also unnecessary: its last
# git action is `git checkout -b <branch>`, roughly 80 lines before it exits
# (webdev-tools/scripts/start-feature-branch.js), so once it returns, HEAD in
# this repo IS the branch name.
#
# Returning to develop afterwards is a hard requirement, not tidiness. git
# refuses to check a branch out in two places at once, so `workmux add` would
# die with "fatal: '<branch>' is already checked out" if the main repo were
# still sitting on the branch the worktree is being created for.
startFeatureBranch() {
    local base_branch="${ENVOY_BASE_BRANCH:-develop}"
    local menu="$ENVOY_TOOLS/webdev-tools/menu.js"
    local branch cmd
    local yellow="" red="" green="" cyan="" reset=""
    if [ -t 1 ]; then
        yellow=$'\033[33m'; red=$'\033[31m'; green=$'\033[32m'
        cyan=$'\033[36m';   reset=$'\033[0m'
    fi

    # Same reasoning as _envoy_check: fail before anything has been created.
    # fzf and gh are in here even though menu.js checks for them too, so a
    # missing one costs nothing instead of a checkout and a pull.
    for cmd in node git fzf gh workmux; do
        if ! command -v "$cmd" >/dev/null 2>&1; then
            printf '%sstartFeatureBranch:%s required command not found: %s\n' \
                "$red" "$reset" "$cmd" >&2
            return 1
        fi
    done

    # The main checkout, deliberately NOT $ENVOY_WEB: that symlink may well be
    # pointing at a worktree, and worktrees cannot be the base for new ones.
    if [ ! -d "$ENVOY_WEB_BASE" ]; then
        printf '%sError:%s %s not found\n' "$red" "$reset" "$ENVOY_WEB_BASE" >&2
        return 1
    fi
    if [ ! -f "$menu" ]; then
        printf '%sError:%s webdev-tools menu not found at %s\n' "$red" "$reset" "$menu" >&2
        return 1
    fi

    cd "$ENVOY_WEB_BASE" || return 1

    printf '%sRefreshing %s in %s...%s\n' "$cyan" "$base_branch" "$ENVOY_WEB_BASE" "$reset"
    git checkout "$base_branch" || return 1
    git pull || return 1
    printf '\n'

    # No `cd` wrapper and no subshell: menu.js inherits this terminal so fzf
    # and inquirer can drive it.
    if ! node "$menu" start-feature-branch "$@"; then
        printf '\n%sstartFeatureBranch:%s start-feature-branch did not complete -- skipping workmux.\n' \
            "$red" "$reset" >&2
        printf '  %s is left on branch: %s\n' \
            "$ENVOY_WEB_BASE" "$(git rev-parse --abbrev-ref HEAD 2>/dev/null)" >&2
        return 1
    fi

    branch=$(git rev-parse --abbrev-ref HEAD) || return 1

    # Belt and braces for the case where the script somehow exits 0 without
    # cutting a branch. Everything it creates is feature/EP-xxxxx-..., so
    # anything else means there is nothing worth building a worktree for.
    case "$branch" in
        feature/*) ;;
        *)
            printf '\n%sstartFeatureBranch:%s expected a feature/* branch, but HEAD is "%s".\n' \
                "$red" "$reset" "$branch" >&2
            printf '  No new branch to hand to workmux.\n' >&2
            return 1
            ;;
    esac

    printf '\n%sNew branch:%s %s%s%s\n' "$green" "$reset" "$cyan" "$branch" "$reset"

    printf '%sReturning %s to %s so the worktree can claim the branch...%s\n' \
        "$yellow" "$ENVOY_WEB_BASE" "$base_branch" "$reset"
    git checkout "$base_branch" || return 1

    printf '%sHanding %s to workmux...%s\n' "$cyan" "$branch" "$reset"
    workmux add "$branch"
}
