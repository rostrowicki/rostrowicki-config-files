#Requires -Version 5.1
<#
.SYNOPSIS
  Deploys the dotfiles in this repo to their Windows locations.
.DESCRIPTION
  Copies files by default (-Link creates symlinks instead; needs Developer Mode or admin).
  Existing different files are backed up as <name>.bak-<timestamp>. Use -WhatIf to preview.
  Never touches identity, credentials or MCP auth: ~/.gitconfig only gets an include entry.
.PARAMETER Only
  Limit to specific components: powershell, oh-my-posh, wezterm, nvim, yazi, vscode, mise, bd, git, copilot.
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [switch]$Link,
    [ValidateSet('powershell', 'oh-my-posh', 'wezterm', 'nvim', 'yazi', 'vscode', 'mise', 'bd', 'git', 'copilot')]
    [string[]]$Only
)

$ErrorActionPreference = 'Stop'
$repo = $PSScriptRoot
$stamp = Get-Date -Format 'yyyyMMddHHmmss'

function Install-Item([string]$Source, [string]$Target) {
    if (-not $PSCmdlet.ShouldProcess($Target, "install from $Source")) { return }
    New-Item -ItemType Directory -Force -Path (Split-Path $Target) | Out-Null
    $existing = Get-Item -LiteralPath $Target -Force -ErrorAction SilentlyContinue
    if ($existing) {
        $same = $existing.LinkType -eq 'SymbolicLink' -and $existing.Target -contains $Source
        if ($same) { return }
        if ($existing.LinkType -ne 'SymbolicLink' -and -not $Link -and
            (Get-FileHash $Source).Hash -eq (Get-FileHash $Target).Hash) { return }
        Move-Item -LiteralPath $Target -Destination "$Target.bak-$stamp"
        Write-Host "  backed up $Target"
    }
    if ($Link) { New-Item -ItemType SymbolicLink -Path $Target -Target $Source | Out-Null }
    else { Copy-Item -LiteralPath $Source -Destination $Target }
    Write-Host "  $Target"
}

function Install-Tree([string]$SourceDir, [string]$TargetDir) {
    Get-ChildItem $SourceDir -Recurse -File | ForEach-Object {
        $rel = $_.FullName.Substring($SourceDir.Length).TrimStart('\')
        Install-Item $_.FullName (Join-Path $TargetDir $rel)
    }
}

$home_ = $HOME
$components = [ordered]@{
    powershell = {
        Install-Item "$repo\powershell\Microsoft.PowerShell_profile.ps1" $PROFILE.CurrentUserCurrentHost
        $docs = [Environment]::GetFolderPath('MyDocuments')
        $ps7 = "$docs\PowerShell\Microsoft.PowerShell_profile.ps1"
        $ps51 = "$docs\WindowsPowerShell\Microsoft.PowerShell_profile.ps1"
        if ($ps7 -ne $PROFILE.CurrentUserCurrentHost) { Install-Item "$repo\powershell\Microsoft.PowerShell_profile.ps1" $ps7 }
        Install-Item "$repo\powershell\Microsoft.PowerShell_profile.ps1" $ps51
    }
    'oh-my-posh' = { Install-Item "$repo\oh-my-posh\unicorn.omp.json" "$home_\.config\oh-my-posh\unicorn.omp.json" }
    wezterm    = { Install-Item "$repo\wezterm\wezterm.lua" "$home_\.config\wezterm\wezterm.lua" }
    nvim       = {
        Install-Item "$repo\nvim\init.lua" "$env:LOCALAPPDATA\nvim\init.lua"
        $colors = "$env:LOCALAPPDATA\nvim-data\site\pack\colors\start\jummidark.vim"
        if (-not (Test-Path $colors) -and $PSCmdlet.ShouldProcess($colors, 'git clone jummidark.vim')) {
            git clone --depth 1 https://github.com/jcherven/jummidark.vim $colors
        }
    }
    yazi       = {
        Install-Tree "$repo\yazi" "$env:APPDATA\yazi\config"
        Write-Host '  run "ya pkg install" to fetch the flavors listed in package.toml'
    }
    vscode     = { Install-Tree "$repo\vscode" "$env:APPDATA\Code\User" }
    mise       = { Install-Item "$repo\mise\config.toml" "$home_\.config\mise\config.toml" }
    bd         = { Install-Item "$repo\bd\config.yaml" "$home_\.config\bd\config.yaml" }
    git        = {
        Install-Item "$repo\git\gitignore_global" "$home_\.gitignore_global"
        $path = ("$repo\git\gitconfig") -replace '\\', '/'
        $included = git config --global --get-all include.path 2>$null
        if ($included -notcontains $path -and $PSCmdlet.ShouldProcess('~/.gitconfig', "include.path $path")) {
            git config --global --add include.path $path
            Write-Host "  ~/.gitconfig includes $path"
        }
    }
    copilot    = {
        Install-Item "$repo\copilot\copilot-instructions.md" "$home_\.copilot\copilot-instructions.md"
        Install-Item "$repo\copilot\copilot-instructions.md" "$home_\copilot-instructions.md"
        Install-Item "$repo\copilot\settings.json" "$home_\.copilot\settings.json"
        Install-Tree "$repo\copilot\skills" "$home_\.copilot\skills"
        if (-not (Test-Path "$home_\.copilot\mcp-config.json")) {
            Write-Host '  mcp-config.json not installed: copy copilot\mcp-config.example.json and fill in placeholders'
        }
    }
}

foreach ($name in $components.Keys) {
    if ($Only -and $name -notin $Only) { continue }
    Write-Host "[$name]"
    & $components[$name]
}
