#!/usr/bin/env bash
set -euo pipefail
repo_dir="$(cd "$(dirname "$0")/.." && pwd -P)"
. "$repo_dir/shell/env.sh"
export DOTFILES_REPO="$repo_dir"
nvim --headless '+Lazy! restore' +qa
nvim --headless '+lua dofile(vim.env.DOTFILES_REPO .. "/scripts/provision.lua")'
