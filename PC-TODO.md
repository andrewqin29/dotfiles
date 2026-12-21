# When back at the PC

`macbook` and `main` are now one setup that adapts to each computer. Work
through this on the PC, then delete this file.

## Before pulling

1. `git status` in `~/dotfiles`. Commit or stash anything there first.
2. `omarchy update`. The Hyprland and plugin changes were made on Omarchy 4.6.1
   with Hyprland 0.57.2, and haven't been tried on anything older.

## Pull

    git switch main && git pull
    nvim --headless "+Lazy! restore" +qa
    hyprctl reload && hyprctl configerrors
    omarchy restart shell

## Then

- **Bluetooth speaker**: its script and service left the repo, so auto-connect
  stops working. To keep it on the PC only:

      cd ~/dotfiles
      rm -f ~/.config/systemd/user/{,default.target.wants/}bt-autoconnect.service
      mkdir -p ~/.local/bin ~/.config/systemd/user
      git show ead6263:bin/bt-autoconnect >~/.local/bin/bt-autoconnect
      chmod +x ~/.local/bin/bt-autoconnect
      git show ead6263:systemd/bt-autoconnect.service |
        sed 's#%h/dotfiles/bin#%h/.local/bin#' >~/.config/systemd/user/bt-autoconnect.service
      systemctl --user daemon-reload
      systemctl --user enable --now bt-autoconnect

- **Old Vim link**: `rm ~/.vimrc` (it points to a file that's gone).
- **`~/dev`**: the Mac uses `~/Dev`. Either works for now. Once the PC is renamed
  too (`mv ~/dev ~/Dev`, if `~/Dev` doesn't exist), remove the `~/dev` fallbacks
  in `bash/bashrc` and `nvim/lua/plugins/notedown.lua`.

## To decide: one file, so both computers get the same

| Setting | PC before | Now (from the Mac) | File |
|---|---|---|---|
| Automatic lock | off | 20 minutes | `omarchy/shell.json` |
| Bar | bottom | top | `omarchy/shell.json` |
| Dock | on | off | `omarchy/shell.json` |
| Dock's file manager | Nautilus | Folio | `omarchy/shell.json` |
| Black screen before "lockscreen died" | 12 s | 5 s, noted as Hyprland's limit | `hypr/looknfeel.lua` |

The last one is there because the PC's Dell drops HDMI on resume. With automatic
lock now on, check that waking the PC from a locked screen still works.

## To check

- **Monet screensaver**: `screensaver/override` now opens its own windows, since
  Omarchy 4.6.1 replaced the launcher it used to edit. Tested on the Mac only:
  run `bash -lc 'omarchy-launch-screensaver force'` and check that the art fills
  the screen and any key closes it.

## What adapts by itself

- **Terminal font**: 11 in `ghostty/config`. The Mac sets 9 in
  `~/.config/ghostty/local`, which isn't in the repo.
- **`pdf`**: uses OpenGL on ARM only, where Vulkan crashes Zathura.
- **`files`**: opens Nautilus if it's installed, otherwise Folio.
- **`install.sh`**: skips Spotify and texlab on ARM.
