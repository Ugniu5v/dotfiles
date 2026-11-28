# setup.ps1 - link this repo into place on a Windows machine.
#
#   git clone https://github.com/Ugniu5v/dotfiles.git $HOME\dotfiles
#   pwsh -File $HOME\dotfiles\setup.ps1
#
# Requires: git, neovim, opencode. Safe to re-run.

$ErrorActionPreference = "Stop"
$repo = "$HOME\dotfiles"

if (-not (Test-Path $repo)) { throw "clone the repo to $repo first" }

# Junction: directory links, no admin rights needed.
$links = @{
    "$env:LOCALAPPDATA\nvim" = "$repo\nvim"
    "$HOME\.config\opencode" = "$repo\opencode"
}
foreach ($dest in $links.Keys) {
    $src  = $links[$dest]
    $item = Get-Item $dest -Force -ErrorAction SilentlyContinue
    if ($item -and $item.LinkType) {
        $item.Delete()                                   # drop old junction, target untouched
    } elseif ($item) {
        Move-Item $dest "$dest.bak-$(Get-Date -f yyyyMMddHHmmss)"
    }
    New-Item -ItemType Junction -Path $dest -Target $src | Out-Null
}

# git identity, so the first commit on this machine works
if (-not (git config --global --get user.name))  { git config --global user.name  "Ugniu5v" }
if (-not (git config --global --get user.email)) { git config --global user.email "140313963+Ugniu5v@users.noreply.github.com" }

# `dot` helper. zshrc and tmux.conf are linked on macOS only.
$line = 'function dot { git -C "$HOME\dotfiles" @args }'
if (-not (Test-Path $PROFILE)) { New-Item -ItemType File -Path $PROFILE -Force | Out-Null }
if (-not (Select-String -Path $PROFILE -Pattern "function dot " -SimpleMatch -Quiet)) {
    Add-Content -Path $PROFILE -Value "`n$line"
}

Write-Host "linked: $repo"
Write-Host "Next: nvim (LazyVim installs plugins), then opencode auth login"
