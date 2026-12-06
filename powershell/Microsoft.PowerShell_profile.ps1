$ompConfig = Join-Path $HOME '.config\oh-my-posh\unicorn.omp.json'
if (Get-Command oh-my-posh -ErrorAction SilentlyContinue) {
    oh-my-posh init pwsh --config $ompConfig | Invoke-Expression
}
if (Get-Command mise -ErrorAction SilentlyContinue) {
    (& mise activate pwsh) -join "`n" | Invoke-Expression
}
Import-Module -Name Terminal-Icons -ErrorAction SilentlyContinue
