# Windows enabled .zshrc
[[ $- != *i* ]] && return

# XDG Base Directory specification
if [[ "$OSTYPE" != "msys"* && "$OSTYPE" != "cygwin"* ]]; then
  export XDG_CONFIG_HOME="$HOME/.config"
  export XDG_CACHE_HOME="$HOME/.cache"
  export XDG_DATA_HOME="$HOME/.local/share"
  export XDG_STATE_HOME="$HOME/.local/state"
fi

# User & Scoop paths
export PATH="/usr/local/bin:/usr/bin/:/bin:$HOME/bin:$HOME/.local/bin:$HOME/scoop/shims:$PATH"
export PATH="$HOME/.cargo/bin:$HOME/go/bin:$HOME/.opencode/bin:$PATH"

export NPM_CONFIG_PREFIX="$HOME/.npm-global"
export PATH="$NPM_CONFIG_PREFIX/bin:$PATH"
export ANTHROPIC_BASE_URL="http://localhost:20128/v1"
export ANTHROPIC_AUTH_TOKEN="omniroute"
export ANTHROPIC_MODEL="auto/best-free"

[[ -f "$HOME/projects/dotfiles/api.env" ]] && source "$HOME/projects/dotfiles/api.env"
[[ -f "$HOME/.local/bin/env" ]] && . "$HOME/.local/bin/env"

# Lazygit path
lazygit() {
    PATH="/d/DevData/scoop/shims:$PATH" command lazygit "$@"
}

# Prompt (Powerlevel10k if installed, else Starship)
if [[ -d "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k" ]]; then
  ZSH_THEME="powerlevel10k/powerlevel10k"
  [[ -f ~/projects/dotfiles/.p10k.zsh ]] && source ~/projects/dotfiles/.p10k.zsh
  [[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh
fi

# Editor & Pager
export EDITOR="nvim"
export SUDO_EDITOR="${EDITOR}"
export VISUAL="${EDITOR}"
export BAT_THEME="base16-256"
export BAT_STYLE="full"
export MANPAGER="nvim +Man!"

export MAKEFLAGS="-j8"
export CMAKE_BUILD_PARALLEL_LEVEL=8
export CARGO_BUILD_JOBS=8

# History
HISTFILE=~/.zsh_history
HISTSIZE=1000000
SAVEHIST=1000000
setopt append_history share_history hist_ignore_space hist_ignore_all_dups
setopt hist_save_no_dups hist_find_no_dups hist_expire_dups_first

# ZSH Options
setopt no_case_glob no_case_match glob_dots glob_complete extended_glob numeric_glob_sort
setopt auto_menu menu_complete list_packed auto_list complete_in_word
setopt correct auto_cd prompt_subst interactive_comments chase_links

# # Waiting dots
# expand-or-complete-with-dots() {
#   echo -n "\e[31m…\e[0m"
#   zle expand-or-complete
#   zle redisplay
# }
# zle -N expand-or-complete-with-dots
# bindkey "^I" expand-or-complete-with-dots

fpath+=${ZSH_CUSTOM:-${ZSH:-~/.oh-my-zsh}/custom}/plugins/zsh-completions/src
autoload -U compinit && compinit

# Oh My Zsh (only loads if ~/.oh-my-zsh is installed)
export ZSH="$HOME/.oh-my-zsh"
if [[ -f "$ZSH/oh-my-zsh.sh" ]]; then
  plugins=(
    fzf-tab
    safe-paste
    vi-mode
    zoxide
    zsh-autopair
    zsh-autosuggestions
    zsh-syntax-highlighting
  )
  source "$ZSH/oh-my-zsh.sh"
else
  bindkey -v
  command -v starship >/dev/null 2>&1 && eval "$(starship init zsh)"
fi

# Aliases (with fallback if eza isn't installed yet)
if command -v eza >/dev/null 2>&1; then
  alias ls='eza -a --icons'
  alias lal='eza -al --icons'
  alias la='eza -a --tree --level=1 --icons'
  alias l.='eza -a | grep -E "^\."'
else
  alias ls='ls -a --color=auto'
  alias lal='ls -al --color=auto'
fi

alias q='exit'
alias z='cd'
alias .1='cd ..'
alias .2='cd ../..'
alias .3='cd ../../..'
alias .4='cd ../../../..'
alias .5='cd ../../../../..'
alias cpv='cp -vi'
alias mvv='mv -vi'
alias rmv='rm -vi'
alias mkdir='mkdir -p'
alias ping='ping -n 5'
alias df='df -h'
alias du='du -h'
alias src='source $HOME/.zshrc'
alias n='nvim'
alias v='vim'
alias dv='dirs -v'
alias grep='grep --color=auto'
alias fz="fzf --preview-window=right:75% --preview 'bat -n --color=always {}'"
alias zsh='nvim ~/.zshrc'

ZLE_RPROMPT_INDENT=0
typeset -A ZSH_HIGHLIGHT_STYLES
ZSH_HIGHLIGHT_STYLES[comment]="fg=#565f89"
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=#565f89"

autoload -z edit-command-line
zle -N edit-command-line
bindkey '^X' edit-command-line

function clear-screen-and-scrollback() {
  printf '\x1Bc'
  zle clear-screen
}
zle -N clear-screen-and-scrollback
bindkey '^L' clear-screen-and-scrollback

# Archive extraction
function ex {
  if [ $# -eq 0 ]; then
    echo "Usage: ex <path/file_name>.<zip|rar|bz2|gz|tar|tbz2|tgz|Z|7z|xz|tar.bz2|tar.gz|tar.xz|zst>"
    return 1
  fi
  for n in "$@"; do
    [ ! -f "$n" ] && echo "'$n' - file doesn't exist" && return 1
    case "${n%,}" in
      *.cbt|*.tar.bz2|*.tar.gz|*.tar.xz|*.tbz2|*.tgz|*.txz|*.tar) tar --auto-compress -xvf "$n" ;;
      *.lzma) unlzma "$n" ;;
      *.lz4) lz4 -d "$n" ;;
      *.bz2) bunzip2 "$n" ;;
      *.cbr|*.rar) unrar x -ad "$n" ;;
      *.gz) gunzip "$n" ;;
      *.cbz|*.epub|*.zip) unzip "$n" ;;
      *.7z|*.apk|*.arj|*.cab|*.cb7|*.chm|*.deb|*.iso|*.lzh|*.msi|*.pkg|*.rpm|*.udf|*.wim|*.xar|*.vhd) 7z x "$n" ;;
      *.xz) unxz "$n" ;;
      *.tar.zst) tar -I zstd -xvf "$n" ;;
      *.zst) zstd -d "$n" ;;
      *) echo "ex: '$n' - unknown archive method" && return 1 ;;
    esac
  done
}

# FZF integration + Tokyo Night theme (using clip.exe on Windows)
if command -v fzf >/dev/null 2>&1; then
  source <(fzf --zsh)
  export FZF_DEFAULT_OPTS=" \
    --style=full --highlight-line --info=inline-right --ansi \
    --color=bg+:#1a1b26 --color=border:#1a1b26 --color=fg:#c0caf5 \
    --color=gutter:#16161e --color=header:#ff9e64 --color=hl+:#ff899d \
    --color=hl:#9fe044 --color=info:#545c7e --color=marker:#ff007c \
    --color=pointer:#ff007c --color=prompt:#2ac3de --color=query:#c0caf5:regular \
    --color=scrollbar:#000000 --color=separator:#ff9e64 --color=spinner:#ff007c"
  export FZF_CTRL_T_OPTS="--walker-skip .git,node_modules,target --preview 'bat -n --color=always {}' --bind 'ctrl-/:change-preview-window(down|hidden|)'"
  export FZF_ALT_C_OPTS="--walker-skip .git,node_modules,target --preview 'eza --tree --color=always {}'"
  export FZF_CTRL_R_OPTS="--bind 'ctrl-y:execute-silent(echo -n {2..} | clip.exe)+abort' --color header:italic --header 'Press CTRL-Y to copy command into clipboard'"
fi

help() { "$@" --help 2>&1 | bat -plhelp; }

# Yazi integration
function y() {
  local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
  yazi "$@" --cwd-file="$tmp"
  IFS= read -r -d '' cwd < "$tmp"
  [ -n "$cwd" ] && [ "$cwd" != "$PWD" ] && builtin cd -- "$cwd"
  rm -f -- "$tmp"
}

yazi_pick_path() {
  local file=$(yazi --chooser-file=>(cat))
  [[ -z "$file" ]] && zle redisplay && return
  LBUFFER+="\"$file\""
  zle redisplay
}
zle -N yazi_pick_path
bindkey '\ey' yazi_pick_path

# Fancy-ctrl-z
fancy-ctrl-z () {
  if [[ $#BUFFER -eq 0 ]]; then
    BUFFER="fg"
    zle accept-line -w
  else
    zle push-input -w
    zle clear-screen -w
  fi
}
zle -N fancy-ctrl-z
bindkey '^Z' fancy-ctrl-z

# Unified mkdir + zoxide jump
mkz() {
  [ "$#" -ne 1 ] && printf 'Usage: mkz <directory>\n' >&2 && return 1
  mkdir -p -- "$1" && z -- "$1"
}

# Optional tools (loaded only if installed on Windows)
command -v zoxide >/dev/null 2>&1 && eval "$(zoxide init zsh)"
command -v carapace >/dev/null 2>&1 && source <(carapace _carapace)
zmodload zsh/complist
zstyle ':completion:*' menu select=1
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format $'\e[1;34m-- %d --\e[0m'
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
# Enable fzf-tab popup + directory/file previews using eza and bat
zstyle ':fzf-tab:*' use-fzf-default-opts yes
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --icons --color=always $realpath'
zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview 'eza -1 --icons --color=always $realpath'
command -v tv >/dev/null 2>&1 && eval "$(tv init zsh)"
# Atuin
command -v atuin >/dev/null 2>&1 && eval "$(atuin init zsh)"
bindkey '^[[A' atuin-up-search
command -v atuin >/dev/null 2>&1 && eval "$(atuin init zsh --disable-ctrl-r)"


# Sync win-dotfiles repo
sync-dots() {
  local win_home="/c/Users/$USER"
  local repo_dir="$win_home/win-dotfiles"
  local wt_settings="$win_home/AppData/Local/Packages/Microsoft.WindowsTerminal_8wekyb3d8bbwe/LocalState/settings.json"
  local ps_profile="$win_home/Documents/PowerShell/Microsoft.PowerShell_profile.ps1"
  local ahk_script="$win_home/AppData/Roaming/Microsoft/Windows/Start Menu/Programs/Startup/hotkeys.ahk"

  mkdir -p "$repo_dir/zsh" "$repo_dir/windows-terminal" "$repo_dir/powershell" "$repo_dir/autohotkey" "$repo_dir/scoop"

  [[ -f "$wt_settings" ]] && cp -f "$wt_settings" "$repo_dir/windows-terminal/settings.json"
  [[ -f "$ps_profile" ]] && cp -f "$ps_profile" "$repo_dir/powershell/Microsoft.PowerShell_profile.ps1"
  [[ -f "$ahk_script" ]] && cp -f "$ahk_script" "$repo_dir/autohotkey/hotkeys.ahk"
  [[ -f "$HOME/.zshrc" && ! "$HOME/.zshrc" -ef "$repo_dir/zsh/.zshrc" ]] && cp -f "$HOME/.zshrc" "$repo_dir/zsh/.zshrc"
  [[ -f "$HOME/.p10k.zsh" && ! "$HOME/.p10k.zsh" -ef "$repo_dir/zsh/.p10k.zsh" ]] && cp -f "$HOME/.p10k.zsh" "$repo_dir/zsh/.p10k.zsh"


  if command -v scoop >/dev/null 2>&1; then
    scoop export > "$repo_dir/scoop/scoopfile.json"
  elif [[ -x "/d/DevData/scoop/shims/scoop" ]]; then
    "/d/DevData/scoop/shims/scoop" export > "$repo_dir/scoop/scoopfile.json"
  fi

  git -C "$repo_dir" add .
  git -C "$repo_dir" commit -m "Update Windows configs ($(date '+%Y-%m-%d %H:%M'))"
  git -C "$repo_dir" push
}


# gitstatusd error reporting
GITSTATUS_LOG_LEVEL=DEBUG
