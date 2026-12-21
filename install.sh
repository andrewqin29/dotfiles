#!/bin/bash
# Set up these dotfiles on a fresh Omarchy install, from a terminal on its
# desktop. Safe to run again. Anything replaced is moved to ~/.dotfiles-backup.
set -euo pipefail

dotfiles=$(dirname "$(realpath "$0")")
backup=$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)

if [[ $dotfiles != "$HOME/dotfiles" ]]; then
  echo "Clone this repo to ~/dotfiles; some configs point there." >&2
  exit 1
fi

# link SOURCE TARGET, relative to this repo and the home directory.
link() {
  local source=$dotfiles/$1 target=$HOME/$2
  if [[ $(readlink "$target") == "$source" ]]; then
    return
  fi
  if [[ -e $target || -L $target ]]; then
    mkdir -p "$(dirname "$backup/$2")"
    mv "$target" "$backup/$2"
    echo "Backed up ~/$2"
  fi
  mkdir -p "$(dirname "$target")"
  ln -s "$source" "$target"
}

echo "== Packages"
# Spotify and texlab aren't in the ARM repos (Spotify is a web app there).
if [[ $(uname -m) != aarch64 ]]; then
  omarchy-pkg-add spotify texlab
fi
omarchy-pkg-add zathura zathura-pdf-mupdf claude-desktop \
  biber perl-file-homedir perl-yaml-tiny texlive-{basic,bibtexextra,binextra,fontsextra} \
  texlive-{fontsrecommended,latex,latexextra,latexrecommended,mathscience}
omarchy-default-terminal --install ghostty
omarchy-default-browser --install chrome
xdg-mime default org.pwmt.zathura-pdf-mupdf.desktop application/pdf

# Skip Chrome's "Who's using Chrome?" picker.
chrome_flags=~/.config/chrome-flags.conf
grep -qsx -- --profile-directory=Default "$chrome_flags" || echo --profile-directory=Default >>"$chrome_flags"

# Edits terminal configs in place, so it goes before they're linked.
omarchy-display-text-size 14

echo "== Links"
link bash/inputrc .inputrc
link bin/screensaver-dim .local/bin/screensaver-dim
link bin/texwork .local/bin/texwork
link fastfetch/config.jsonc .config/fastfetch/config.jsonc
link ghostty/config .config/ghostty/config
for file in "$dotfiles"/hypr/*.lua; do
  link "hypr/${file##*/}" ".config/hypr/${file##*/}"
done
link latex/latexindent.yaml .config/latexindent/settings.yaml
link latex/latexmkrc .latexmkrc
link latex/macros.sty latex/macros.sty
link latex/template.tex latex/template/main.tex
link nvim .config/nvim
link omarchy/shell.json .config/omarchy/shell.json
for plugin in "$dotfiles"/omarchy/plugins/*; do
  link "omarchy/plugins/${plugin##*/}" ".config/omarchy/plugins/${plugin##*/}"
done
link starship/starship.toml .config/starship.toml
link tmux/tmux.conf .config/tmux/tmux.conf
link wallpaper/vantablack .config/omarchy/backgrounds/vantablack
link zathura/zathurarc .config/zathura/zathurarc

# latexindent only takes an absolute path here.
printf 'paths:\n  - %s\n' ~/.config/latexindent/settings.yaml >~/.config/latexindent/indentconfig.yaml

grep -qs dotfiles/bash/bashrc ~/.bashrc || echo 'source ~/dotfiles/bash/bashrc' >>~/.bashrc
grep -qs dotfiles/screensaver/override ~/.bash_profile ||
  echo 'export PATH="$HOME/dotfiles/screensaver/override:$PATH"' >>~/.bash_profile

echo "== Neovim plugins"
[[ -d ~/Dev/notedown ]] || git clone https://github.com/andrewqin29/notedown.git ~/Dev/notedown
nvim --headless "+Lazy! restore" +qa

echo "== Desktop"
omarchy theme set vantablack
omarchy theme bg set ~/.config/omarchy/backgrounds/vantablack/creation_of_adam-braille-256x64.png
omarchy restart shell
hyprctl reload

echo "Done. Log out and back in to finish."
