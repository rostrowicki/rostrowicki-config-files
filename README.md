# Dotfiles

Personal Windows development environment: shell, terminal, editors, file manager, git and GitHub Copilot CLI. Public repo, so it contains **no** secrets, identities, employer-specific names or machine paths (see [Security](#security)).

## Layout

| Folder | Deployed to | Notes |
|---|---|---|
| `powershell/` | `$PROFILE` | initializes oh-my-posh from `~/.config/oh-my-posh/` and loads Terminal-Icons |
| `oh-my-posh/` | `~/.config/oh-my-posh/` | `unicorn.omp.json` (stock theme vendored from oh-my-posh v29.26.1, MIT; edit freely) |
| `wezterm/` | `~/.config/wezterm/` | Gruvbox, split panes, optional `wallpaper.png` next to the config |
| `nvim/` | `%LOCALAPPDATA%\nvim\` | `init.lua`; colorscheme [jummidark.vim](https://github.com/jcherven/jummidark.vim) cloned by the installer |
| `yazi/` | `%APPDATA%\yazi\config\` | config, theme, custom gruvbox flavor; other flavors via `ya pkg install` |
| `vscode/` | `%APPDATA%\Code\User\` | `settings.json`, `keybindings.json` (extensions not tracked) |
| `git/` | included from `~/.gitconfig` | delta pager, difftastic, VS Code merge tool, global ignore |
| `mise/`, `bd/` | `~/.config/<tool>/` | mise tool list, [beads](https://github.com/gastownhall/beads) config |
| `copilot/` | `~/.copilot/` | generic personal instructions, settings, generic skills, MCP template |
| `legacy/` | not deployed | old Vim/vim-plug `init.vim`, NetBeans/Eclipse keymap profile |

## Install

```powershell
git clone https://github.com/rostrowicki/rostrowicki-config-files
cd rostrowicki-config-files
.\install.ps1 -WhatIf          # preview
.\install.ps1                  # copy files (differing targets are backed up as *.bak-<timestamp>)
.\install.ps1 -Link            # or symlink (Developer Mode / admin) so edits flow back into the repo
.\install.ps1 -Only git,nvim   # subset
```

Per-machine steps the script deliberately does not do:

```powershell
git config --global user.name  "<name>"
git config --global user.email "<email>"
Copy-Item copilot\mcp-config.example.json ~\.copilot\mcp-config.json   # then replace <ADO_ORGANIZATION>
```

## Prerequisites

Scripted: `install\windows\install-tools.ps1` (Windows 11, winget) or `install/linux/install-tools.sh` (Fedora, dnf) install the tools below plus Nerd Fonts (Hack, FiraCode, FiraMono, CascadiaCode). Both are idempotent; skip parts with `-SkipTools`/`-SkipFonts` (`--skip-tools`/`--skip-fonts` on Linux). Note `install.ps1` deploys Windows paths only.

Manual equivalent with winget (or Chocolatey/Scoop equivalents):

```powershell
winget install Git.Git Neovim.Neovim wez.wezterm sxyazi.yazi dandavison.delta Wilfred.difftastic jdx.mise JanDeDobbeleer.OhMyPosh Microsoft.PowerShell Microsoft.VisualStudioCode GitHub.cli
Install-Module Terminal-Icons -Scope CurrentUser   # prompt icons need a Nerd Font (see below)
mise install                      # tools from mise/config.toml (bd)
```

Optional PowerShell extras: [fzf](https://github.com/junegunn/fzf) + [PSFzf](https://github.com/kelleyma49/PSFzf), [z](https://www.powershellgallery.com/packages/z). Fonts: a [Nerd Font](https://www.nerdfonts.com/font-downloads) (Hack / FiraCode / CaskaydiaCove) for WezTerm, oh-my-posh and Terminal-Icons.

## Copilot CLI

- `copilot/copilot-instructions.md` is installed to `~/.copilot/` and `~/` (the latter is what IDE hosts read).
- `copilot/skills/` holds only generic skills. Work-specific skills, agents, knowledge-base tooling and permission/approval lists live in a private repo.
- MCP servers: `mcp-config.example.json` uses public endpoints only; ADO is configured read-only with an explicit tool allow-list.

## Security

Never commit: `~/.claude.json`, `~/.codex/`, `~/.npmrc`, `~/.ssh/`, `~/.copilot/config.json`, `mcp-config.json`, `permissions-config.json`, session stores, OAuth caches, `.env` files, or anything with tokens/PATs. `.gitignore` blocks the usual names, but review `git diff --cached` before every push. Replace organization names, usernames and absolute user paths with placeholders or `~`/env vars.
