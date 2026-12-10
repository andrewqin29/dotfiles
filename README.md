# dotfiles

My [Omarchy](https://omarchy.org) setup.

## New machine

Install Omarchy, then in a terminal on its desktop:

```bash
gh auth login
gh repo clone andrewqin29/dotfiles ~/dotfiles
~/dotfiles/install.sh
```

Log out and back in when it's done.

`install.sh` installs packages, links everything here into place (moving what
was there to `~/.dotfiles-backup`), installs the Neovim plugins and sets the
theme. It's safe to run again, e.g. if Omarchy replaces a link with a file.

Things to adjust per machine:

- **Monitors**: `hypr/monitors.lua`. Displays other than the Dell S2725DS use
  Omarchy's automatic scale. The screensaver art and wallpapers are made for
  2560x1440 at 1.6x.
- **Bluetooth speaker**: its address is in `bin/bt-autoconnect`. Pair it first.
- **Java**: `mise use -g java maven`, and put jdtls on the PATH for Neovim.

## Layout

| Folder | What's in it |
|---|---|
| `bash`, `tmux`, `starship`, `ghostty`, `fastfetch`, `vim`, `zathura` | Config for each tool |
| `bin`, `systemd` | Scripts, and the service that runs `bt-autoconnect` |
| `hypr` | Overrides of Omarchy's Hyprland defaults |
| `latex` | Macros, template and latexmk/latexindent settings, linked into `~/latex` |
| `nvim` | Neovim; markdown notes use [notedown](https://github.com/andrewqin29/notedown) |
| `omarchy` | Bar layout, and bar/notification plugins cloned from Omarchy's |
| `screensaver` | Monet screensaver; `build.sh` makes its art |
| `wallpaper` | Wallpapers, and the script that makes them |
