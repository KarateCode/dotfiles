alias ss='cd ~/.ssh'

# Overrides Omarchy's `c' (opencode); its aliases file is sourced before this one.
alias c='cd ~/.config'

alias la='eza -l --icons --git -a'
alias lt='eza --tree --level=2 --long --icons --git'
alias models='fd -t f --format "{/}" . server/models/core server/models/b2b server/models/integration server/models/publish | sd "\-model" "" | sd ".ts" "" | sort'
alias jobs='mongosh $DATABASE_NAME --quiet --eval "JSON.stringify(db.JobLog.find().toArray())" | yq -r ".[].type" | sort'
alias b='cd -'
alias jimmy_bob='claude'
alias e='cd ~/code/envoy-web-base'
alias weather='curl wttr.in/Belmont,Michigan'
alias gitbd='~/dotfiles/scripts/delete_local_git_branches.sh'
alias bounceenv='~/dotfiles/scripts/setup_local_env.sh'
alias ddownloads='~/dotfiles/scripts/delete_download_files.sh'
alias hss='~/dotfiles/scripts/ssh_fzf.sh'
alias tssh='~/dotfiles/scripts/tunnel_ssh.sh'
alias tkill='if pids=$(lsof -t -i :27018); then echo "$pids" | xargs kill && echo "Tunnel killed"; else echo "No tunnel active"; fi'
alias van='~/dotfiles/scripts/emacs-editor.sh'
# spotify_player opens but Enter plays nothing -- rebuild the Connect state
alias healthySpotify='~/dotfiles/scripts/spotify_fix_playback.sh'
# live queue view, for a pane beside spotify_player
alias queueSpotify='~/dotfiles/scripts/spotify_queue.sh'
# full-res superfile image previews inside tmux (passes through as-is outside it)
alias spf='~/dotfiles/scripts/spf-tmux.py'
alias wm='workmux'
# open an existing worktree, resuming claude's last conversation there
alias wmo='workmux open --continue'
alias wms='workmux sidebar off; sleep 1; workmux sidebar --session --width 52'
alias wmrm='workmux remove --keep-branch'
# alias van='emacs --init-directory=/Users/michaelschneider/vanilla-emacs'
alias jme='jdev --toggleview="table" --filter="Me"'
alias ntc='~/dotfiles/scripts/npm-test-concurrent.sh'

alias nr='npm run'
alias nt='npm run test:concurrent'
alias nrt='npm run test-one'
alias nrs='npm run test:server'
alias nru='npm run test:utilities'
alias nrc='npm run test:client'

alias cod='git checkout develop --ignore-other-worktrees'
alias pd='git pull origin develop'
alias ns='cd ~/code/envoy-web/server && ./bin/run-dev-server'
alias o='~/dotfiles/scripts/next_rebase_file.sh'
alias gd='~/dotfiles/scripts/next_git_diff_file.sh'
alias fa='~/dotfiles/scripts/next_git_add_file.sh'
alias fr='~/dotfiles/scripts/next_git_checkout_file.sh'
alias fo='~/dotfiles/scripts/next_git_ours_file.sh'
alias ft='~/dotfiles/scripts/next_git_theirs_file.sh'
alias cf='~/dotfiles/scripts/next_vs_code_file.sh'
alias ef='~/dotfiles/scripts/next_emacs_file.sh'
alias omf='git ls-files --others --exclude-standard | xargs sub && git ls-files -m | xargs sub'
alias reseed='npm run db:seed -- --email michael.schneider@envoyplatform.com'
alias ptq='npm run task process-tasks-queue'
alias task='AWS_PROFILE=appropos npm run task'
alias tasks='npm run tasks'
alias job='env AWS_PROFILE=appropos APPROPOS_ENV=local ./server/bin/run-node server/bin/task-runner.js background-job-runner --integrationARN="arn:aws:sns:us-east-1:506597054164:appropos-integration-local-error" --forceRun=true'
alias cemacs="xargs sh -c 'emacs $@ < /dev/tty' emacs"
alias preview="fzf --preview 'bat --style=numbers --color=always {}'"
alias ms="~/dotfiles/scripts/mongo_shell_inline.sh"
alias msf="~/dotfiles/scripts/mongo_shell_file.sh"
alias mt='~/dotfiles/scripts/mongo_tui_launch.sh'
alias editor='~/dotfiles/scripts/editor.sh'
alias snippets='~/dotfiles/scripts/snippets-list.sh'
alias deleteMany='~/dotfiles/scripts/select_from_table.sh'
alias colorCsv='bat -l yaml --style=plain'

# slk in a transparent Ghostty window. Shared with the Omarchy menu entry,
# which runs in non-interactive bash and so cannot call an alias.
alias slkg='~/dotfiles/scripts/slkg.sh'

alias ds='node ~/code/tools-and-infrastructure/webdev-tools/menu.js'
alias onering='~/code/tools-and-infrastructure/scripts/developer/one-ring/onering.sh'

if [[ "$(uname)" == "Linux" ]]; then
    # Stop Ctrl-Z from suspending foreground jobs (bat, less, man, psql...).
    # This is the tty line discipline's `susp' control character, handled by
    # the kernel -- not by bash, and not by Ghostty. It resets on every new
    # pty, so it has to run per-shell here rather than in a one-time setup
    # script. Emacs is unaffected either way: it puts the tty in raw mode and
    # handles C-z itself (see init_omarchy.el, where C-z is bound to undo).
    # Trade-off: no more `C-z` + `bg`. Use `kill -STOP <pid>` if you need it,
    # or swap `undef` for '^]' to relocate suspend instead of removing it.
    # Verify with: stty -a | tr ';' '\n' | grep susp
    [[ -t 0 ]] && stty susp undef

    # GNU coreutils: -G means "hide the group column", not "colorize".
    alias ls='ls --color=auto'

    # bash runs EVERY element of a pipeline in a subshell, so `... | while read`
    # would run select_env in a subshell and throw away everything it exports.
    # Capture fzf's choice first, then call select_env in the current shell.
    alias se='_envfile=$(ls ~/code/tools-and-infrastructure/scripts/developer/environments | fzf) && select_env "$_envfile"'

    alias sl='systemctl suspend'

    # Required after editing emacs/ -- the daemon only reads init.el at startup.
    # systemd owns it here, so do not pkill (Restart=on-failure would race a second daemon).
    alias bounceEmacs='systemctl --user restart emacs'

    # fzf picker for the audio output; '*' marks the one in use.
    alias audio='~/dotfiles/scripts/audio_output_fzf.sh'

    # -t forces a TTY (tmux needs one); zsh -lc because non-interactive ssh
    # misses Homebrew's PATH, where tmux lives on the mac.
    alias m3ssh="ssh m3 -t 'zsh -lc \"tmux attach -t dev-env\"'"

    # Leaked puppeteer browsers from older prod versions. Only kills ones whose
    # parent died; an in-progress test run is left alone.
    alias pupOrphans='~/dotfiles/scripts/puppeteer-orphans.sh'
    alias pupKill='~/dotfiles/scripts/puppeteer-orphans.sh kill'
    alias uncommit='git reset --soft HEAD~1'

    # GNU sed: -i takes no argument.
    alias fix_known_hosts="cd ~/.ssh; sed -i '/UserKnownHostsFile/d' config; cd -"
else
    # BSD ls: -G colorizes.
    alias ls='ls -G'

    # zsh runs the LAST element of a pipeline in the current shell, so the vars
    # select_env exports survive the loop.
    alias se='ls ~/code/tools-and-infrastructure/scripts/developer/environments | fzf | while read -r env; do select_env "$env"; done'

    alias sl='pmset sleepnow'

    # No systemd here, so kill and relaunch. --init-directory is required on macOS.
    alias bounceEmacs='pkill -9 emacs; emacs --init-directory="$HOME/.config/emacs" --daemon'

    # BSD sed: -i requires an (empty) backup-suffix argument.
    alias fix_known_hosts="cd ~/.ssh; sed -i '' '/UserKnownHostsFile/d' config; cd -"
fi

alias gl='bash ~/dotfiles/scripts/grep-git-log.sh'
alias ccont='git cherry-pick --continue'
alias rcont='git rebase --continue; git status'
alias cmf='git ls-files --others --exclude-standard | xargs code; git ls-files -m | xargs code'

alias cb='git symbolic-ref --short HEAD'
alias gits='git status'
alias co='git checkout'
alias cob='git checkout -b'
alias gitc='git commit -m'
alias gitb='git branch'
alias gitd='git diff'
alias gita='git add -A . && git status'
alias gitl='git log'
alias gpull='git pull origin `git symbolic-ref --short HEAD` --rebase'
alias gpush='git push origin `git symbolic-ref --short HEAD`'
alias cof='bash ~/dotfiles/scripts/checkout_feature.sh'
alias stash='git add -A .; git stash; git status'
alias pop='git stash pop; git reset HEAD .; git status'
alias rmautodump='rm auto_dump_*.tar.gz; rm -rf auto_dump_*'
alias fcode='fzf | cut -d ":" -f 1 | xargs code'

alias zoomStandup='open "https://www.google.com/url?q=https://us02web.zoom.us/j/82805374636?pwd%3DNwXUUX2gzxKnGS3RPbtkajA8XbPO9P.1&sa=D&source=calendar&ust=1788267953010219&usg=AOvVaw0Owhubit6EB_ckCfPn6HEH"'
alias zoomSprintPlanning='open "https://www.google.com/url?q=https://us02web.zoom.us/j/81579226907?pwd%3DRlNOV29VVGZiV0ppbWJjc2FvMVphQT09&sa=D&source=calendar&ust=1788267954294587&usg=AOvVaw3WLdfPmsW4MeX5m7_6dhnQ"'

alias gt="~/dotfiles/scripts/colorize_go_tests.bash"
alias gtr="~/dotfiles/scripts/colorize_go_test_run.bash"
alias lastc='git log -p -1'

# opencode wrapper that auto-registers with workmux sidebar
oc() {
  # Register with workmux after opencode starts (background with delay)
  (sleep 1 && workmux register-agent 2>/dev/null) &
  opencode "$@"
}

getSeed() {
    strings "$1" | grep -m1 '"inputs"' | jq -r '.. | (.seed?, .noise_seed?) // empty'
}

# alias emacs='emacs -nw'
