$ompConfig = Join-Path $HOME '.config\oh-my-posh\unicorn.omp.json'
if (Get-Command oh-my-posh -ErrorAction SilentlyContinue) {
    oh-my-posh init pwsh --config $ompConfig | Invoke-Expression
}
if (Get-Command mise -ErrorAction SilentlyContinue) {
    if ($PSVersionTable.PSVersion.Major -lt 7) { $env:MISE_PWSH_CHPWD_WARNING = 0 }
    (& mise activate pwsh) -join "`n" | Invoke-Expression
}
Import-Module -Name Terminal-Icons -ErrorAction SilentlyContinue

Set-Alias pbcopy Set-Clipboard
Set-Alias pbpaste Get-Clipboard
