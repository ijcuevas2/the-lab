# Restore this Neovim config on Windows.
#
#   .\install.ps1           copy config\ to %LOCALAPPDATA%\nvim
#   .\install.ps1 -Link     symlink instead (needs Developer Mode or an admin shell)
#
# An existing config is moved aside to nvim.bak-<timestamp>, and Neovim's
# plugin data (%LOCALAPPDATA%\nvim-data) too, so plugins reinstall cleanly
# from lazy-lock.json.
#
# If scripts are blocked, run once:
#   Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
param([switch]$Link)

$ErrorActionPreference = "Stop"

$src   = Join-Path $PSScriptRoot "config"
$dest  = Join-Path $env:LOCALAPPDATA "nvim"
$data  = Join-Path $env:LOCALAPPDATA "nvim-data"
$stamp = Get-Date -Format "yyyyMMdd-HHmmss"

# Move a path aside to a backup name that doesn't exist yet.
function Backup($path) {
    $b = "$path.bak-$stamp"; $n = 1
    while (Test-Path $b) { $b = "$path.bak-$stamp-$n"; $n++ }
    Write-Host "Backing up $path -> $b"
    Move-Item $path $b
}

if (Test-Path $dest) {
    $item = Get-Item $dest -Force
    if ($item.LinkType -and ($item.Target -contains $src)) {
        Write-Host "$dest already links to $src; nothing to do."
        exit 0
    }
    Backup $dest
    if (Test-Path $data) { Backup $data }
}

if ($Link) {
    New-Item -ItemType SymbolicLink -Path $dest -Target $src | Out-Null
    Write-Host "Linked $dest -> $src"
} else {
    Copy-Item $src $dest -Recurse
    Write-Host "Copied config to $dest"
}

Write-Host ""
Write-Host "Next: start nvim. lazy.nvim installs the plugins on first launch."
Write-Host "Then run :Lazy restore to pin them to lazy-lock.json, and :checkhealth."
