#!/usr/bin/env bash
set -euo pipefail
repo_dir="$(cd "$(dirname "$0")" && pwd -P)"
mode=""
setup_shell=1
for arg in "$@"; do
  case "$arg" in
    --skip-deps|--link-only) mode="$arg" ;;
    --no-shell) setup_shell=0 ;;
    *) echo "Usage: $0 [--skip-deps|--link-only] [--no-shell]" >&2; exit 2 ;;
  esac
done
if [ "$(id -u)" = 0 ]; then
  echo 'Run as your normal user; dependency installation invokes sudo as needed.' >&2; exit 1
fi
if [ -n "${NVIM_APPNAME:-}" ] && [ "$NVIM_APPNAME" != nvim ]; then
  echo 'Unset NVIM_APPNAME before installing this nvim configuration.' >&2; exit 1
fi
if [ -z "$mode" ]; then bash "$repo_dir/scripts/dependencies.sh"; fi
config_dir="${XDG_CONFIG_HOME:-$HOME/.config}"
backup_dir="${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/backups/$(date +%Y%m%d-%H%M%S)-$$"
mkdir -p "$config_dir" "$config_dir/dotfiles"
link_config() {
  local source_path="$1" target_path="$2" label="$3"
  if [ -L "$target_path" ] && [ "$(readlink "$target_path")" = "$source_path" ]; then return; fi
  if [ -e "$target_path" ] || [ -L "$target_path" ]; then
    mkdir -p "$backup_dir"
    mv "$target_path" "$backup_dir/$label"
    echo "Backed up $label to $backup_dir"
  fi
  ln -s "$source_path" "$target_path"
}
link_config "$repo_dir/nvim" "$config_dir/nvim" nvim
link_config "$repo_dir/shell/env.sh" "$config_dir/dotfiles/env.sh" env.sh
source_line='[ ! -r "${XDG_CONFIG_HOME:-$HOME/.config}/dotfiles/env.sh" ] || . "${XDG_CONFIG_HOME:-$HOME/.config}/dotfiles/env.sh"'
shell_files=("$HOME/.profile" "$HOME/.bashrc")
if [ "$(uname -s)" = Darwin ] || [ -e "$HOME/.zshrc" ]; then shell_files+=("$HOME/.zshrc"); fi
if [ "$setup_shell" = 1 ]; then
for shell_file in "${shell_files[@]}"; do
  if ! grep -Fqx "$source_line" "$shell_file" 2>/dev/null; then
    mkdir -p "$backup_dir"
    if [ -e "$shell_file" ]; then cp -p "$shell_file" "$backup_dir/$(basename "$shell_file")"; fi
    printf '\n# Shared Neovim dotfiles environment\n%s\n' "$source_line" >> "$shell_file"
  fi
done
fi
. "$repo_dir/shell/env.sh"
if [ "$mode" != --link-only ]; then
  bash "$repo_dir/scripts/restore.sh"
  bash "$repo_dir/scripts/doctor.sh"
fi
echo "Installed: $config_dir/nvim -> $repo_dir/nvim"
echo 'Open a new terminal before using nvim, or source shell/env.sh in this terminal.'
