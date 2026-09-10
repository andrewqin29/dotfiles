# Neovim dotfiles: macOS + Windows 11 / WSL2

The same Neovim config on both machines: Rose Pine, dashboard artwork,
Telescope, Neo-tree, LazyGit, Blink/LuaSnip, and Rust/C/C++/Python language servers.
Plugins are pinned in `nvim/lazy-lock.json`. Compiled plugins and parsers are
installed locally on each machine, never copied from macOS to Linux.

## Windows setup

1. In an administrator PowerShell, install WSL if needed:

   ```powershell
   wsl --install -d Ubuntu-24.04
   ```

   Restart if requested, launch Ubuntu, and create your Linux user. Run the
   remaining shell commands **inside Ubuntu**, as that normal user.

2. Clone this private repository into your Linux home directory (`~/dotfiles`,
   not `/mnt/c/...`). Sign in once using GitHub CLI's browser/device flow:

   ```bash
   sudo apt update && sudo apt install -y git gh
   gh auth login --hostname github.com --git-protocol https --web
   gh repo clone andrewqin29/dotfiles ~/dotfiles
   cd ~/dotfiles
   bash install.sh
   source shell/env.sh
   nvim
   ```

   Follow the login instructions and authorize Git access when prompted. If
   Ubuntu cannot open a browser, open the displayed URL in your Windows browser
   and enter the displayed code. If you already configured a GitHub SSH key
   inside WSL, you can instead use
   `git clone git@github.com:andrewqin29/dotfiles.git ~/dotfiles`.
   If `~/dotfiles` is an existing clone of this repo, use `git pull --ff-only`
   there instead of cloning; commit or stash any local edits first.

   The installer uses sudo only for apt packages. Neovim 0.12.4,
   tree-sitter CLI 0.26.12, and LazyGit 0.65.0 are installed under
   `~/.local/share/dotfiles/tools`, with links in `~/.local/bin`. Official
   downloads are SHA256 checked. It also installs Rust/rust-analyzer,
   clangd, Python, Node/Pyright, ripgrep, and compiler tools. Existing Rust
   installations are retained; rust-analyzer and rust-src are added through
   rustup when available. The first run needs Internet access and can take
   several minutes. Rerun after an interrupted installation.

3. On **Windows**, install [JetBrainsMono Nerd Font](https://www.nerdfonts.com/font-downloads)
   (download JetBrainsMono, extract the ZIP, select its `.ttf` files, and choose
   Install). In Windows Terminal → Settings → Ubuntu profile → Appearance,
   choose **JetBrainsMono Nerd Font** and save. Reopen the terminal if the new
   font is not listed. Fonts installed only inside Linux do not configure
   Windows Terminal.

4. Clipboard integration selects `win32yank.exe` automatically in WSL. The
   installer supplies it. Keep WSL Windows-executable interop enabled. Test
   `yy` in Neovim → paste into Notepad, then copy from Notepad → `p` in Neovim.
   `:checkhealth vim.provider` reports the selected provider. The installer
   checks helper execution without reading or overwriting your clipboard.

Ubuntu 24.04+ is the supported automated WSL path (Python 3.12+). The binary
installer handles x86_64 and aarch64 Linux. On Windows ARM64 the clipboard
helper uses Windows 11's x64 emulation; that combination needs device testing.

## macOS setup

With [Homebrew](https://brew.sh) and the Xcode command-line tools installed:

```bash
cd ~/dotfiles  # or wherever this repository is cloned
bash install.sh
source shell/env.sh
nvim
```

Homebrew adds missing dependencies without upgrading unrelated packages.
Neovim must be >=0.12 and tree-sitter CLI >=0.26.1; if an older installed
version fails the check, run `brew upgrade neovim tree-sitter` and retry.
The original development baseline was Neovim 0.12.4 / tree-sitter 0.26.12.
macOS continues using pbcopy/pbpaste. Your existing Ghostty settings stay in
place; select JetBrainsMono Nerd Font in your preferred terminal.

## Installation behavior and backups

- `~/.config/nvim` links to this checkout's `nvim/` directory. Keep the checkout.
- Existing configs are moved into timestamped backups under
  `~/.local/state/dotfiles/backups/`. XDG_CONFIG_HOME and XDG_STATE_HOME overrides
  are honored. Existing data/cache/plugin directories are not removed.
- A shared PATH/EDITOR source line is added once to `.profile`, `.bashrc`, and
  `.zshrc` on macOS (or when `.zshrc` already exists on Linux). Changed shell
  files are backed up before the source line is appended. No other shell
  settings are replaced.
- `bash install.sh --skip-deps` links/restores/checks using existing tools.
- `bash install.sh --link-only` only makes links and adds the environment line.
- Add `--no-shell` to leave shell startup files untouched.
- `bash scripts/doctor.sh` checks tools, plugin commands, configured LSPs,
  and actual Treesitter highlighting. It returns nonzero on failures.
- Do not run the installer with sudo, or with a custom NVIM_APPNAME.

To roll back: close Neovim, remove **the symlink** at `~/.config/nvim`, and move
its saved `nvim` backup back to that location. Remove the marked shared
environment source line from shell files if desired. Do not replace whole
shell files from backups after making unrelated edits to them.

## Keep the machines in sync

On the computer where you make config changes:

```bash
git add nvim scripts shell install.sh README.md
git commit -m "Update Neovim configuration"
git push
```

On the other computer, from the repository:

```bash
git pull --ff-only
bash scripts/restore.sh
bash scripts/doctor.sh
```

`restore.sh` restores committed plugin revisions and installs/verifies all
14 configured parsers. Add languages in `nvim/lua/config/parsers.lua`, then
rerun it. Treesitter highlighting starts for filetypes with installed parsers;
experimental Treesitter indentation is used only when an indent query exists.

The dashboard's **Update plugins** button intentionally runs `:Lazy sync`.
Use it when you want newer versions, test them, then commit the changed
`nvim/lazy-lock.json`. For normal migration use restore, not sync.

Blink stays on release series 1.x, downloads a platform-specific fuzzy matcher,
and falls back to its Lua matcher if a binary is unavailable. No Cargo build
step is required for completion. Rust remains installed for Rust development.

LSP tools run **inside the same OS as Neovim**. Open Rust files in Cargo
projects, Python files with the correct virtual environment selected/activated,
and C/C++ projects with `compile_commands.json` when their build needs it.
The global Pyright server does not install each project's Python dependencies.
No formatter or debugger is added beyond the original configuration.

## Verification and limits

The installer validates all 21 locked plugin revisions and all 14 parser/query
pairs. The included GitHub Actions workflow repeats a clean installation on
Ubuntu 24.04. See `VALIDATION.md` for the checks actually performed on this
revision; existence of a workflow does not mean it has run.

Final Windows checks are visual font rendering and clipboard transfer both
ways. Linux tooling checks cannot prove Windows Terminal settings or WSL
interop work on an unseen PC.

## Sources

- [Treesitter main-branch API and requirements](https://github.com/nvim-treesitter/nvim-treesitter#quickstart)
- [Lazy lockfile restoration](https://lazy.folke.io/usage/lockfile)
- [Neovim clipboard providers](https://neovim.io/doc/user/provider/)
- [WSL Linux filesystem guidance](https://learn.microsoft.com/en-us/windows/wsl/filesystems)
- [Windows Terminal appearance](https://learn.microsoft.com/en-us/windows/terminal/customize-settings/profile-appearance)
