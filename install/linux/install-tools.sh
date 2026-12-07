#!/usr/bin/env bash
# Installs the tools these dotfiles configure (Fedora, dnf) plus Nerd Fonts.
# Idempotent. Usage: install-tools.sh [--skip-tools] [--skip-fonts] [--fonts "Hack FiraCode"]
set -euo pipefail

SKIP_TOOLS=0
SKIP_FONTS=0
FONTS="Hack FiraCode FiraMono CascadiaCode"
while [[ $# -gt 0 ]]; do
  case "$1" in
    --skip-tools) SKIP_TOOLS=1 ;;
    --skip-fonts) SKIP_FONTS=1 ;;
    --fonts) FONTS="$2"; shift ;;
    *) echo "unknown option: $1" >&2; exit 2 ;;
  esac
  shift
done

if ! grep -qi '^ID=fedora' /etc/os-release; then
  echo "This script targets Fedora." >&2
  exit 1
fi

install_tools() {
  sudo dnf install -y dnf-plugins-core curl unzip fontconfig git neovim git-delta difftastic gh

  # Microsoft repo: PowerShell and VS Code
  if [[ ! -f /etc/yum.repos.d/microsoft-prod.repo ]]; then
    sudo rpm --import https://packages.microsoft.com/keys/microsoft.asc
    sudo curl -fsSL -o /etc/yum.repos.d/microsoft-prod.repo "https://packages.microsoft.com/config/fedora/$(rpm -E %fedora)/prod.repo"
  fi
  if [[ ! -f /etc/yum.repos.d/vscode.repo ]]; then
    printf '[code]\nname=Visual Studio Code\nbaseurl=https://packages.microsoft.com/yumrepos/vscode\nenabled=1\ngpgcheck=1\ngpgkey=https://packages.microsoft.com/keys/microsoft.asc\n' |
      sudo tee /etc/yum.repos.d/vscode.repo >/dev/null
  fi
  sudo dnf install -y powershell code

  # mise: official repo
  if [[ ! -f /etc/yum.repos.d/mise.repo ]]; then
    sudo dnf config-manager addrepo --from-repofile=https://mise.jdx.dev/rpm/mise.repo
  fi
  sudo dnf install -y mise

  # WezTerm and yazi: COPR
  sudo dnf copr enable -y wezfurlong/wezterm-nightly
  sudo dnf install -y wezterm
  sudo dnf copr enable -y lihaohong/yazi
  sudo dnf install -y yazi

  # oh-my-posh: official installer
  if ! command -v oh-my-posh >/dev/null; then
    mkdir -p "$HOME/.local/bin"
    curl -fsSL https://ohmyposh.dev/install.sh | bash -s -- -d "$HOME/.local/bin"
  fi

  # markitdown via uv
  sudo dnf install -y uv
  if ! uv tool list | grep -q '^markitdown'; then
    uv tool install 'markitdown[all]'
  fi

  # Terminal-Icons for the PowerShell profile
  pwsh -NoProfile -Command "if (-not (Get-Module -ListAvailable Terminal-Icons)) { Install-Module Terminal-Icons -Scope CurrentUser -Force }"

  echo 'Ensure ~/.local/bin is on PATH, then run "mise install" for tools from mise/config.toml'
}

install_fonts() {
  local dir="$HOME/.local/share/fonts/NerdFonts" tmp name
  mkdir -p "$dir"
  for name in $FONTS; do
    tmp="$(mktemp -d)"
    curl -fsSL "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/${name}.zip" -o "$tmp/$name.zip"
    mkdir -p "$dir/$name"
    unzip -qo "$tmp/$name.zip" -x '*.md' 'LICENSE*' -d "$dir/$name"
    rm -rf "$tmp"
    echo "  $name Nerd Font installed"
  done
  fc-cache -f "$dir"
}

if [[ $SKIP_TOOLS -eq 0 ]]; then echo '[tools]'; install_tools; fi
if [[ $SKIP_FONTS -eq 0 ]]; then echo '[fonts]'; install_fonts; fi
