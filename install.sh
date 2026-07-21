#!/usr/bin/env bash
# --------------------------------------------------------------------------------
#  Operator terminal stack installer (Ubuntu/Debian)
#  Installs WezTerm + zsh + Starship + Nerd Font + banner tools, then symlinks
#  the configs in this directory into place. Idempotent; backs up existing files.
#
#    ./install.sh            # full install
#    ./install.sh --links    # only (re)create config symlinks, skip apt/installs
# --------------------------------------------------------------------------------
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LINKS_ONLY="${1:-}"
say() { printf '\033[1;32m[+]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[!]\033[0m %s\n' "$*"; }

backup_and_link() {  # $1 = source in repo, $2 = destination
  local src="$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [ -e "$dst" ] && [ ! -L "$dst" ]; then
    mv "$dst" "$dst.bak.$(date +%s)"
    warn "backed up existing $dst"
  fi
  ln -sfn "$src" "$dst"
  say "linked $dst -> $src"
}

if [ "$LINKS_ONLY" != "--links" ]; then
  say "Installing packages (sudo required)..."
  sudo apt update

  # Banner / shell / art tools available in apt
  sudo apt install -y zsh git curl unzip figlet fontconfig

  # lolcat (apt name varies; fall back to gem)
  sudo apt install -y lolcat || { sudo apt install -y ruby && sudo gem install lolcat; }

  # fastfetch (PPA gives a current build; falls back to neofetch)
  if ! command -v fastfetch >/dev/null; then
    sudo add-apt-repository -y ppa:zhangsongcui3371/fastfetch 2>/dev/null && sudo apt update \
      && sudo apt install -y fastfetch || sudo apt install -y neofetch
  fi

  # WezTerm (official Gemfury apt repo - see wezterm.org/install/linux.html)
  if ! command -v wezterm >/dev/null; then
    say "Installing WezTerm..."
    sudo rm -f /etc/apt/sources.list.d/wezterm.list /usr/share/keyrings/wezterm.gpg  # clear any stale/bad repo
    curl -fsSL https://apt.fury.io/wez/gpg.key | sudo gpg --yes --dearmor -o /usr/share/keyrings/wezterm-fury.gpg
    echo 'deb [signed-by=/usr/share/keyrings/wezterm-fury.gpg] https://apt.fury.io/wez/ * *' \
      | sudo tee /etc/apt/sources.list.d/wezterm.list >/dev/null
    sudo chmod 644 /usr/share/keyrings/wezterm-fury.gpg
    if ! { sudo apt update && sudo apt install -y wezterm; }; then
      warn "APT repo install failed - falling back to AppImage (no root needed)."
      mkdir -p ~/.local/bin
      curl -fL https://github.com/wezterm/wezterm/releases/download/nightly/WezTerm-nightly-Ubuntu24.04.AppImage \
        -o ~/.local/bin/wezterm && chmod +x ~/.local/bin/wezterm
      warn "Installed WezTerm AppImage to ~/.local/bin/wezterm - ensure ~/.local/bin is on your PATH."
    fi
  fi

  # Starship prompt
  command -v starship >/dev/null || curl -sS https://starship.rs/install.sh | sh -s -- -y

  # JetBrainsMono Nerd Font
  if ! fc-list | grep -qi "JetBrainsMono Nerd Font"; then
    say "Installing JetBrainsMono Nerd Font..."
    mkdir -p ~/.local/share/fonts && tmp="$(mktemp -d)"
    curl -fLo "$tmp/JBM.zip" \
      https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip
    unzip -o "$tmp/JBM.zip" -d ~/.local/share/fonts/JetBrainsMono >/dev/null
    fc-cache -f && rm -rf "$tmp"
  fi

  # zsh plugins (autosuggestions + syntax highlighting)
  mkdir -p ~/.zsh/plugins
  [ -d ~/.zsh/plugins/zsh-autosuggestions ] || \
    git clone -q https://github.com/zsh-users/zsh-autosuggestions ~/.zsh/plugins/zsh-autosuggestions
  [ -d ~/.zsh/plugins/zsh-syntax-highlighting ] || \
    git clone -q https://github.com/zsh-users/zsh-syntax-highlighting ~/.zsh/plugins/zsh-syntax-highlighting

  # navi — searchable, runnable cheatsheets (Ctrl-G widget)
  if ! command -v navi >/dev/null; then
    say "Installing navi…"
    sudo apt install -y navi 2>/dev/null \
      || cargo install navi 2>/dev/null \
      || bash <(curl -fsSL https://raw.githubusercontent.com/denisidoro/navi/master/scripts/install) \
      || warn "navi auto-install failed — see github.com/denisidoro/navi#installation"
  fi
  # fzf powers navi's picker (and is great on its own)
  sudo apt install -y fzf || true

  # Multiplexers (both; pick whichever you prefer at runtime)
  sudo apt install -y tmux
  if ! command -v zellij >/dev/null; then
    curl -L https://github.com/zellij-org/zellij/releases/latest/download/zellij-x86_64-unknown-linux-musl.tar.gz \
      | tar xz -C "$(mktemp -d)" && sudo install "$(find /tmp -name zellij -type f 2>/dev/null | head -1)" /usr/local/bin/ 2>/dev/null || \
      warn "zellij auto-install skipped — grab it from github.com/zellij-org/zellij/releases"
  fi
fi

# --- Symlink configs ----------------------------------------------------------------
say "Linking configs..."
backup_and_link "$DIR/zsh/.zshrc"            "$HOME/.zshrc"
backup_and_link "$DIR/starship/starship.toml" "$HOME/.config/starship.toml"
backup_and_link "$DIR/wezterm/wezterm.lua"    "$HOME/.config/wezterm/wezterm.lua"
backup_and_link "$DIR/tmux/tmux.conf"         "$HOME/.tmux.conf"
backup_and_link "$DIR/tmux/cockpit.tmux.conf" "$HOME/.config/tmux/cockpit.tmux.conf"  # optional WezTerm-parity tmux
backup_and_link "$DIR/fastfetch/config.jsonc" "$HOME/.config/fastfetch/config.jsonc"
backup_and_link "$DIR/fastfetch/logo.txt"     "$HOME/.config/fastfetch/logo.txt"
backup_and_link "$DIR/navi"                   "$HOME/.config/terminal/navi"        # whole dir: every *.cheat is loaded

# --- Default shell ---------------------------------------------------------------
if [ "$SHELL" != "$(command -v zsh)" ]; then
  warn "Set zsh as your login shell:  chsh -s \$(which zsh)   (then log out/in)"
fi

say "Done. Open WezTerm (or run 'zsh'), and set the terminal font to 'JetBrainsMono Nerd Font'."
say "Operator helpers: target <ip> . eng <name> . vpnip . serve . rsh . ports <ip>"
