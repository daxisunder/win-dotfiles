# --- 1. Prompt (Starship if installed, clean Tokyo Night fallback otherwise) ---
if (Get-Command starship -ErrorAction SilentlyContinue) {
    Invoke-Expression (&starship init powershell)
} else {
    function prompt {
        $loc = (Get-Location).Path.Replace($HOME, "~")
        "`e[38;2;122;162;247m$loc`e[0m `e[38;2;187;154;247m❯`e[0m "
    }
}

# --- 2. Vi Mode & Smart History (PSReadLine) ---
Set-PSReadLineOption -EditMode Vi
Set-PSReadLineOption -PredictionSource History
Set-PSReadLineOption -PredictionViewStyle ListView
Set-PSReadLineOption -BellStyle None

# Up/Down arrows search history matching what you already typed
Set-PSReadLineKeyHandler -Key UpArrow -Function HistorySearchBackward
Set-PSReadLineKeyHandler -Key DownArrow -Function HistorySearchForward

# Ctrl+Space or Tab to accept inline/list predictions
Set-PSReadLineKeyHandler -Key Ctrl+Spacebar -Function AcceptSuggestion

# --- 3. Tokyo Night OLED Syntax Highlighting ---
Set-PSReadLineOption -Colors @{
    Command            = '#7aa2f7'
    Parameter          = '#bb9af7'
    Operator           = '#89ddff'
    Variable           = '#c0caf5'
    String             = '#9ece6a'
    Number             = '#ff9e64'
    Type               = '#2ac3de'
    Comment            = '#565f89'
    Keyword            = '#bb9af7'
    Error              = '#f7768e'
    Selection          = '#202230'
    InlinePrediction   = '#414868'
}

# --- 4. Editor & Linux-Style Aliases ---
$env:EDITOR = "nvim"
$env:VISUAL = "nvim"

Set-Alias -Name n -Value nvim
Set-Alias -Name vim -Value nvim
Set-Alias -Name g -Value git
Set-Alias -Name lg -Value lazygit

function ll { Get-ChildItem -Force @args }
function la { Get-ChildItem -Force @args }
function .. { Set-Location .. }
function ... { Set-Location ..\.. }
function which ($cmd) { (Get-Command $cmd -ErrorAction SilentlyContinue).Source }
function reload { . $PROFILE }

function sync-dots {
    $repoDir = "$env:USERPROFILE\win-dotfiles"
    $startup = [Environment]::GetFolderPath("Startup")
    $wtSettings = "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json"

    Copy-Item $wtSettings "$repoDir\windows-terminal\settings.json" -Force
    Copy-Item $PROFILE "$repoDir\powershell\Microsoft.PowerShell_profile.ps1" -Force
    Copy-Item "$startup\hotkeys.ahk" "$repoDir\autohotkey\hotkeys.ahk" -Force
    scoop export > "$repoDir\scoop\scoopfile.json"

    git -C $repoDir add .
    git -C $repoDir commit -m "Update Windows configs ($(Get-Date -Format 'yyyy-MM-dd HH:mm'))"
    git -C $repoDir push
}
