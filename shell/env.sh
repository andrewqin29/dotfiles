# Shared by bash/zsh and the installer; no machine-specific usernames.
case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) export PATH="$HOME/.local/bin:$PATH" ;; esac
case ":$PATH:" in *":$HOME/.cargo/bin:"*) ;; *) export PATH="$HOME/.cargo/bin:$PATH" ;; esac
case ":$PATH:" in *":$HOME/.local/share/dotfiles/npm/node_modules/.bin:"*) ;; *) export PATH="$HOME/.local/share/dotfiles/npm/node_modules/.bin:$PATH" ;; esac
if [ "$(uname -s)" = Darwin ]; then
  for dotfiles_llvm in /opt/homebrew/opt/llvm/bin /usr/local/opt/llvm/bin; do
    if [ -d "$dotfiles_llvm" ]; then
      case ":$PATH:" in *":$dotfiles_llvm:"*) ;; *) export PATH="$dotfiles_llvm:$PATH" ;; esac
      break
    fi
  done
  unset dotfiles_llvm
fi
export EDITOR=nvim
export VISUAL=nvim
