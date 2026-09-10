#!/usr/bin/env bash
set -euo pipefail
repo_dir="$(cd "$(dirname "$0")/.." && pwd -P)"
. "$repo_dir/shell/env.sh"
failed=0
for tool in nvim git rg lazygit tree-sitter cc curl tar cargo rust-analyzer clangd node pyright-langserver; do
  if command -v "$tool" >/dev/null; then
    printf 'OK %-20s %s\n' "$tool" "$(command -v "$tool")"
  else echo "MISSING $tool"; failed=1; fi
done
if command -v nvim >/dev/null; then
  nvim --headless -u NONE -i NONE -n '+lua if vim.fn.has("nvim-0.12") == 0 then vim.cmd("cquit 1") end' +qa || { echo 'Neovim >= 0.12 required'; failed=1; }
fi
if command -v tree-sitter >/dev/null; then
  version="$(tree-sitter --version | awk '{print $2}')"
  if ! python3 -c 'import sys; assert tuple(map(int, sys.argv[1].split(".")[:3])) >= (0,26,1)' "$version"; then
    echo 'tree-sitter CLI >= 0.26.1 required'; failed=1
  fi
fi
if command -v rust-analyzer >/dev/null; then rust-analyzer --version || failed=1; fi
if [ -n "${WSL_INTEROP:-}" ] || { [ -r /proc/sys/kernel/osrelease ] && grep -qi microsoft /proc/sys/kernel/osrelease; }; then
  # win32yank 0.1.1 has no --version flag. With no arguments it prints
  # usage and exits nonzero, without opening the Windows clipboard.
  clipboard_usage=""
  if command -v win32yank.exe >/dev/null; then
    clipboard_usage="$(win32yank.exe 2>&1 || true)"
  fi
  if [[ "$clipboard_usage" == *"Usage:"* && "$clipboard_usage" == *"win32yank -o [--lf]"* && "$clipboard_usage" == *"win32yank -i [--crlf]"* ]]; then
    echo 'OK Windows clipboard helper can execute (clipboard contents were not accessed).'
  else echo 'WSL clipboard helper cannot execute; check Windows executable interop.'; failed=1; fi
fi
if [ "$failed" != 0 ]; then exit 1; fi
if [ "${1:-}" != --tools-only ]; then
  export DOTFILES_REPO="$repo_dir"
  nvim --headless '+lua dofile(vim.env.DOTFILES_REPO .. "/scripts/check.lua")'
fi
