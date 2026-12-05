#!/usr/bin/env sh
# Restore this Neovim config on macOS or Linux.
#
#   ./install.sh            copy config/ to ~/.config/nvim
#   ./install.sh --link     symlink instead (edits in the repo apply live)
#
# An existing config is moved aside to ~/.config/nvim.bak-<timestamp>, and
# Neovim's plugin data/state/cache for that config too, so plugins reinstall
# cleanly from lazy-lock.json.
set -eu

here=$(cd "$(dirname "$0")" && pwd)
src="$here/config"
dest="${XDG_CONFIG_HOME:-$HOME/.config}/nvim"
stamp=$(date +%Y%m%d-%H%M%S)

# Move $1 aside to a backup name that doesn't exist yet.
backup() {
  b="$1.bak-$stamp"; n=1
  while [ -e "$b" ] || [ -L "$b" ]; do b="$1.bak-$stamp-$n"; n=$((n + 1)); done
  echo "Backing up $1 -> $b"
  mv "$1" "$b"
}

link=0
case "${1:-}" in
  --link) link=1 ;;
  "") ;;
  *) echo "usage: $0 [--link]" >&2; exit 2 ;;
esac

if [ -e "$dest" ] || [ -L "$dest" ]; then
  if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
    echo "$dest already links to $src; nothing to do."
    exit 0
  fi
  backup "$dest"
  for d in "${XDG_DATA_HOME:-$HOME/.local/share}/nvim" \
           "${XDG_STATE_HOME:-$HOME/.local/state}/nvim" \
           "${XDG_CACHE_HOME:-$HOME/.cache}/nvim"; do
    if [ -e "$d" ]; then backup "$d"; fi
  done
fi

mkdir -p "$(dirname "$dest")"
if [ "$link" -eq 1 ]; then
  ln -s "$src" "$dest"
  echo "Linked $dest -> $src"
else
  cp -R "$src" "$dest"
  echo "Copied config to $dest"
fi

echo
echo "Next: start nvim. lazy.nvim installs the plugins on first launch."
echo "Then run :Lazy restore to pin them to lazy-lock.json, and :checkhealth."
