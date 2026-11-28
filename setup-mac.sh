#!/usr/bin/env bash
# setup-mac.sh - link this repo into place on a macOS machine.
#
#   gh auth login                                              # repo is private
#   git clone https://github.com/Ugniu5v/dotfiles.git ~/dotfiles
#   bash ~/dotfiles/setup-mac.sh
#
# Requires: git, neovim, tmux, fzf, zoxide, gh. Safe to re-run.

set -euo pipefail

repo="$HOME/dotfiles"
if [ ! -d "$repo/.git" ]; then
    echo "clone the repo to $repo first:"
    echo "  git clone https://github.com/Ugniu5v/dotfiles.git $repo"
    exit 1
fi

pairs=(
    "$HOME/.zshrc:$repo/zshrc"
    "$HOME/.tmux.conf:$repo/tmux.conf"
    "$HOME/.aerospace.toml:$repo/aerospace.toml"
    "$HOME/.config/nvim:$repo/nvim"
    "$HOME/.config/opencode:$repo/opencode"
)

mkdir -p "$HOME/.config"
for pair in "${pairs[@]}"; do
    dest="${pair%%:*}"
    src="${pair#*:}"
    if [ -L "$dest" ]; then
        rm "$dest"                                        # old link, target untouched
    elif [ -e "$dest" ]; then
        mv "$dest" "$dest.bak-$(date +%Y%m%d%H%M%S)"      # keep real files, never delete
    fi
    ln -s "$src" "$dest"
    echo "linked $dest -> $src"
done

# git identity, so the first commit on this machine works
[ -n "$(git config --global --get user.name)" ] || git config --global user.name "Ugniu5v"
[ -n "$(git config --global --get user.email)" ] || git config --global user.email "140313963+Ugniu5v@users.noreply.github.com"

missing=""
for bin in git nvim tmux fzf zoxide gh; do
    command -v "$bin" >/dev/null 2>&1 || missing="$missing $bin"
done
[ -z "$missing" ] || echo "missing binaries:$missing"

echo "linked: $repo"
echo "Next: open a new terminal, run nvim (LazyVim installs plugins), then opencode auth login"
