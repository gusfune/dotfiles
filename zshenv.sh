# .zshenv — sourced for every shell (interactive, non-interactive, scripts).
# Keep minimal: only env that cron/scripts absolutely need.

# Default editor — in .zshenv so `git commit`, `crontab -e`, and anything
# launched outside a login shell still pick it up. Omarchy ships neither nano
# nor vi, so the SSH branch picks the first editor that actually exists.
if [ -n "$SSH_CONNECTION" ]; then
  for _ed in nvim nano vi; do
    command -v "$_ed" >/dev/null 2>&1 && { export EDITOR="$_ed"; break; }
  done
  unset _ed
elif command -v zed >/dev/null 2>&1; then
  export EDITOR=zed
else
  export EDITOR=nvim
fi
export SUDO_EDITOR="$EDITOR"

# Claude Code env. Here, not in .zprofile, so sessions started outside a login
# shell (GUI apps, VS Code tasks, Orca agents, scripts) get it too.
export USER_TYPE="ant"
export CLAUDE_CODE_DISABLE_1M_CONTEXT=1
export CLAUDE_CODE_DISABLE_ADAPTIVE_THINKING=1
export CLAUDE_CODE_DISABLE_AUTO_MEMORY=1
export CLAUDE_CODE_SUBAGENT_MODEL=sonnet

# Rust toolchain (needed by non-interactive cargo scripts).
[ -s "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"

# PATH helpers (prepend/append only if dir exists; dedupe). Defined here rather
# than in .zprofile so non-login shells get them too; .zshenv always runs first.
path_prepend() { [ -d "$1" ] || return; PATH=":${PATH//:$1:/:}"; PATH="$1:${PATH#:}"; }
path_append()  { [ -d "$1" ] || return; PATH=":${PATH//:$1:/:}"; PATH="${PATH#:}:$1"; }

# `ssh host cmd` (mosh-server, rsync) runs no .zprofile, so brew shellenv never
# fires. Appended so .zprofile's prepend still wins in login shells.
path_append /opt/homebrew/bin

# Omarchy environment. Exports OMARCHY_PATH — which 70-odd omarchy-* commands
# read — and appends the mise shims to PATH.
#
# bash gets this from /etc/profile.d/omarchy.sh and again from its rc chain.
# zsh gets neither: Arch ships no /etc/zsh, so zsh never reads /etc/profile.
# It belongs in .zshenv rather than .zprofile because .zshenv is the only file
# that runs for *every* zsh — `zsh -c omarchy-menu` is not a login shell and
# would otherwise start with no OMARCHY_PATH at all.
#
# It must run BEFORE the path_prepend below: env-bootstrap *appends*
# ~/.local/bin and the mise shims, and ~/.dotfiles/bin has to stay in front of
# both. The file is POSIX (case/export only) and guards its own PATH edits, so
# sourcing it twice costs nothing.
[ -r /usr/share/omarchy/default/bash/env-bootstrap ] && \
  . /usr/share/omarchy/default/bash/env-bootstrap

# mise shims. Omarchy already appended these in env-bootstrap above, and
# $OMARCHY_PATH is the signal that it happened; every other machine prepends
# them here. Prepending is what lets mise own node and ruby on macOS: brew
# shellenv prepends /opt/homebrew/bin, which holds a node that gemini-cli and
# kimi-code depend on and that therefore cannot be uninstalled, and /usr/bin
# holds a ruby 2.6. An appended shim loses to both.
#
# Re-running this on Omarchy would not be harmless: path_prepend strips the
# entry and re-adds it at the front, which would put the mise-installed claude
# ahead of the wrapper below on the very next shell.
#
# Deliberately not `mise activate zsh` — see the comment in .zshrc. The shims
# directory does not exist until the first `mise install` and path_prepend
# returns early when a directory is missing, so a fresh machine needs
# `mise install` and then a new shell.
[ -z "$OMARCHY_PATH" ] && path_prepend "$HOME/.local/share/mise/shims"

# bin/claude shadows the real Claude Code launcher so every session gets the
# Claude Plus system prompt. It lives here, not in .zprofile, because VS Code
# terminals, tmux panes, subshells and scripts are not login shells and would
# otherwise reach the real binary. .zprofile prepends it a second time, after
# it prepends ~/.local/bin, to keep the wrapper in front for login shells too.
path_prepend "$HOME/.dotfiles/bin"
export PATH
