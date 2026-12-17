# arch-config

Dotfiles for [bbh](https://github.com/mirror-shades/bbh): hypr, waybar, ghostty, helix.

This repo is checked out directly as `~/.config`. The `.gitignore` ignores everything
except the folders above, so other programs' config stays out of git.

- New machine: `bbh/setup dotfiles` sets it up (backs up anything in the way).
- Update configs: `git -C ~/.config pull`. This never touches the bbh script.
- Update the script: `git -C ~/.local/share/bbh pull`. This never touches configs.
- Per-machine settings (monitors, input) go in `~/.config/hypr/local.lua`, which is ignored.
