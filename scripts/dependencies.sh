#!/usr/bin/env bash
set -euo pipefail
repo_dir="$(cd "$(dirname "$0")/.." && pwd -P)"
. "$repo_dir/shell/env.sh"
case "$(uname -s)" in
  Darwin)
    if ! command -v brew >/dev/null; then
      echo 'Install Homebrew from https://brew.sh, then rerun install.sh.' >&2; exit 1
    fi
    # Only add missing dependencies; do not upgrade unrelated Mac packages.
    for pair in nvim:neovim git:git rg:ripgrep lazygit:lazygit tree-sitter:tree-sitter clangd:llvm node:node python3:python; do
      tool="${pair%%:*}"; formula="${pair#*:}"
      if ! command -v "$tool" >/dev/null; then brew install "$formula"; fi
    done
    if ! xcrun --find clang >/dev/null 2>&1; then
      echo 'Run xcode-select --install, finish that installation, then rerun install.sh.' >&2; exit 1
    fi
    ;;
  Linux)
    if ! command -v apt-get >/dev/null; then
      echo 'Automatic Linux setup supports Ubuntu/Debian. See README for manual dependencies.' >&2; exit 1
    fi
    sudo apt-get update
    sudo apt-get install -y git curl ca-certificates build-essential clangd python3 python3-venv nodejs npm unzip xz-utils ripgrep wl-clipboard
    python3 "$repo_dir/scripts/linux-tools.py"
    ;;
  *) echo 'Supported systems: macOS and Linux (including WSL2).' >&2; exit 1 ;;
esac
if ! command -v rustup >/dev/null; then
  if command -v rust-analyzer >/dev/null && command -v cargo >/dev/null; then
    echo 'Using existing Rust toolchain.'
  else
    rustup_script="$(mktemp)"
    curl --fail --location --proto '=https' --tlsv1.2 https://sh.rustup.rs -o "$rustup_script"
    sh "$rustup_script" -y --profile minimal --no-modify-path
    rm "$rustup_script"
  fi
fi
if command -v rustup >/dev/null; then rustup component add rust-analyzer rust-src; fi
if ! command -v pyright-langserver >/dev/null; then
  npm install --prefix "$HOME/.local/share/dotfiles/npm" pyright@1.1.413
fi
bash "$repo_dir/scripts/doctor.sh" --tools-only
