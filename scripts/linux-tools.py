#!/usr/bin/env python3
"""Install checksum-verified official Linux binaries under the user's home."""
import gzip
import hashlib
import io
import json
import os
from pathlib import Path
import platform
import sys
import shutil
import tarfile
import tempfile
import time
import urllib.request
import zipfile

if sys.version_info < (3, 12):
    raise SystemExit("Python 3.12+ required; use Ubuntu 24.04 or newer.")

root = Path(__file__).resolve().parent
manifest = json.loads((root / "artifacts.json").read_text())
arch = platform.machine()
if arch not in ("x86_64", "aarch64"):
    raise SystemExit(f"Unsupported CPU architecture: {arch}")
install_root = Path.home() / ".local/share/dotfiles/tools"
bin_dir = Path.home() / ".local/bin"
install_root.mkdir(parents=True, exist_ok=True)
bin_dir.mkdir(parents=True, exist_ok=True)

def fetch(url, digest):
    with urllib.request.urlopen(url, timeout=120) as response:
        data = response.read()
    if hashlib.sha256(data).hexdigest() != digest:
        raise RuntimeError(f"SHA256 mismatch: {url}")
    return data

def link(source, name):
    target = bin_dir / name
    if target.is_symlink() and target.resolve() == source.resolve():
        return
    if target.exists() or target.is_symlink():
        backup = target.with_name(name + ".backup-" + str(time.time_ns()))
        target.rename(backup)
        print(f"Backed up {target} to {backup}")
    target.symlink_to(source)

for tool in ("nvim", "treesitter", "lazygit"):
    artifact = manifest[tool][arch]
    dest = install_root / (tool + "-" + artifact["sha256"][:12])
    name = "tree-sitter" if tool == "treesitter" else tool
    executable = dest / ("bin/nvim" if tool == "nvim" else name)
    if not executable.exists():
        data = fetch(artifact["url"], artifact["sha256"])
        with tempfile.TemporaryDirectory(dir=install_root) as temp:
            stage = Path(temp) / "payload"
            stage.mkdir()
            if tool == "treesitter":
                (stage / name).write_bytes(gzip.decompress(data))
            elif tool == "lazygit":
                with tarfile.open(fileobj=io.BytesIO(data), mode="r:gz") as tar:
                    member = next(m for m in tar if m.name.lstrip("./") == "lazygit" and m.isfile())
                    (stage / name).write_bytes(tar.extractfile(member).read())
            else:
                with tarfile.open(fileobj=io.BytesIO(data), mode="r:gz") as tar:
                    # Python 3.12+ supplies the safe data extraction filter.
                    tar.extractall(stage, filter="data")
                stage = next(p for p in stage.iterdir() if p.is_dir())
            binary = stage / ("bin/nvim" if tool == "nvim" else name)
            binary.chmod(0o755)
            stage.rename(dest)
    link(executable, name)
    print(f"Installed {name}: {executable}")

is_wsl = "microsoft" in platform.release().lower() or bool(os.environ.get("WSL_INTEROP"))
if is_wsl:
    dest = install_root / "win32yank-0.1.1"
    executable = dest / "win32yank.exe"
    if not executable.exists():
        data = fetch("https://github.com/equalsraf/win32yank/releases/download/v0.1.1/win32yank-x64.zip",
                     "247c9a05b94387a884b49d3db13f806b1677dfc38020f955f719be6902260cd6")
        with zipfile.ZipFile(io.BytesIO(data)) as archive:
            binary = archive.read("win32yank.exe")
        dest.mkdir(exist_ok=True)
        executable.write_bytes(binary)
        executable.chmod(0o755)
    link(executable, "win32yank.exe")
