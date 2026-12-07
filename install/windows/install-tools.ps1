#Requires -Version 5.1
<#
.SYNOPSIS
  Installs the tools these dotfiles configure (Windows 11, winget) plus Nerd Fonts.
.DESCRIPTION
  Idempotent: already-installed packages/fonts are skipped. Run before ..\..\install.ps1.
.PARAMETER SkipTools
  Do not install winget packages / PowerShell modules.
.PARAMETER SkipFonts
  Do not install Nerd Fonts.
.PARAMETER Fonts
  Nerd Font archive names (https://github.com/ryanoasis/nerd-fonts/releases).
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [switch]$SkipTools,
    [switch]$SkipFonts,
    [string[]]$Fonts = @('Hack', 'FiraCode', 'FiraMono', 'CascadiaCode')
)

$ErrorActionPreference = 'Stop'

# winget id -> command; a tool already on PATH (e.g. via scoop/mise) is skipped
$packages = [ordered]@{
    'Git.Git' = 'git'; 'Neovim.Neovim' = 'nvim'; 'wez.wezterm' = 'wezterm'; 'sxyazi.yazi' = 'yazi'
    'dandavison.delta' = 'delta'; 'Wilfred.difftastic' = 'difft'; 'jdx.mise' = 'mise'
    'JanDeDobbeleer.OhMyPosh' = 'oh-my-posh'; 'Microsoft.PowerShell' = 'pwsh'
    'Microsoft.VisualStudioCode' = 'code'; 'GitHub.cli' = 'gh'; 'astral-sh.uv' = 'uv'
}

function Install-Packages {
    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) { throw 'winget not found (install App Installer from the Microsoft Store).' }
    foreach ($id in $packages.Keys) {
        if (Get-Command $packages[$id] -ErrorAction SilentlyContinue) { Write-Host "  $id already available"; continue }
        winget list --id $id --exact --accept-source-agreements *> $null
        if ($LASTEXITCODE -eq 0) { Write-Host "  $id already installed"; continue }
        if ($PSCmdlet.ShouldProcess($id, 'winget install')) {
            winget install --id $id --exact --silent --accept-package-agreements --accept-source-agreements
        }
    }
    if (-not (Get-Module -ListAvailable Terminal-Icons) -and $PSCmdlet.ShouldProcess('Terminal-Icons', 'Install-Module')) {
        Install-Module Terminal-Icons -Scope CurrentUser -Force
    }
    # uv is only on PATH in a new shell right after its first install
    $uv = Get-Command uv -ErrorAction SilentlyContinue
    if ($uv -and -not (& uv tool list 2>$null | Select-String '^markitdown') -and $PSCmdlet.ShouldProcess('markitdown', 'uv tool install')) {
        uv tool install 'markitdown[all]'
    }
    elseif (-not $uv) { Write-Host '  uv not on PATH yet: open a new shell and re-run to install markitdown' }
    Write-Host '  open a new shell (PATH changes), then run "mise install" for tools from mise\config.toml'
}

# Per-user font install (no admin): copy to the user fonts folder and register under HKCU.
function Install-NerdFonts {
    $dir = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows\Fonts'
    $reg = 'HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Fonts'
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    foreach ($name in $Fonts) {
        if (Get-ChildItem $dir, "$env:WINDIR\Fonts" -Filter "$name*NerdFont*" -ErrorAction SilentlyContinue) {
            Write-Host "  $name Nerd Font already installed"; continue
        }
        if (-not $PSCmdlet.ShouldProcess("$name Nerd Font", 'download and install')) { continue }
        $tmp = Join-Path ([IO.Path]::GetTempPath()) "nf-$name-$([guid]::NewGuid().ToString('N'))"
        New-Item -ItemType Directory -Force -Path $tmp | Out-Null
        try {
            $zip = Join-Path $tmp "$name.zip"
            Invoke-WebRequest "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/$name.zip" -OutFile $zip -UseBasicParsing
            Expand-Archive $zip -DestinationPath $tmp
            Get-ChildItem $tmp -Recurse -Include *.ttf, *.otf | ForEach-Object {
                $target = Join-Path $dir $_.Name
                Copy-Item $_.FullName $target -Force
                $type = if ($_.Extension -eq '.otf') { 'OpenType' } else { 'TrueType' }
                New-ItemProperty -Path $reg -Name "$($_.BaseName) ($type)" -Value $target -PropertyType String -Force | Out-Null
            }
            Write-Host "  $name Nerd Font installed"
        }
        finally { Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue }
    }
    Write-Host '  restart terminals/editors to pick up new fonts'
}

if (-not $SkipTools) { Write-Host '[tools]'; Install-Packages }
if (-not $SkipFonts) { Write-Host '[fonts]'; Install-NerdFonts }
