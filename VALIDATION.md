# Validation

2026-09-09, macOS ARM64, Neovim 0.12.4.

- Clean, isolated XDG configuration/data/cache/state; downloaded plugins from GitHub.
- All 21 plugin HEAD revisions match the committed lazy-lock.json; lockfile unchanged.
- All 14 parsers built from source and their highlight queries loaded successfully.
- Treesitter actively highlighted Rust, C, C++, Python, and Lua scratch buffers.
- Telescope, Neo-tree, and LazyGit commands loaded successfully; Lualine setup passed.
- Rust-analyzer, Pyright, and clangd each attached and initialized in scratch projects.
- Blink downloaded its macOS fuzzy-matcher binary without a Cargo build step.
- Installer preserved an existing config in a timestamped backup; repeating it kept
  the same symlink and did not create a second config backup.
- Bash syntax and Python syntax checked.
- Applied to the live Mac config with backups; plugin/parser restore and doctor passed.

The Ubuntu GitHub Actions workflow is the clean Linux installation check.
Its result is visible under the repository's Actions tab. Windows clipboard
transfer and Windows Terminal font rendering require testing on the target PC.
