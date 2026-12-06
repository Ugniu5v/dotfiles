export PATH=$PATH:/Users/ugnius/.spicetify

export CLICOLOR=1
export LSCOLORS="ExFxBxDxCxegedabagacad"

export PATH=$PATH:$HOME/.dotnet
export PATH="/opt/homebrew/bin:$PATH"

# Python 3.13 Configuration
# Prioritize Python 3.13 in PATH so it's used by default
export PATH="/Library/Frameworks/Python.framework/Versions/3.13/bin:$PATH"

# vscode
export PATH="$PATH:/Applications/Visual Studio Code.app/Contents/Resources/app/bin"

# pnpm
export PNPM_HOME="/Users/ugnius/Library/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac
# pnpm end
export PATH="$HOME/.local/bin:$PATH"

[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh

# bun completions
[ -s "/Users/ugnius/.bun/_bun" ] && source "/Users/ugnius/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

# zoxide
eval "$(zoxide init zsh)"

# Fish-like autosuggestions
source "$(brew --prefix)/share/zsh-autosuggestions/zsh-autosuggestions.zsh"

# Syntax highlighting
source "$(brew --prefix)/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"

# fzf: search only Documents, Desktop, and Downloads (skip junk dirs and file types)
FZF_DIRS='"$HOME/Documents" "$HOME/Desktop" "$HOME/Downloads"'
FZF_PRUNE='\( -name .git -o -name node_modules -o -name .next -o -name .venv -o -name venv -o -name __pycache__ -o -name .cache -o -name .idea -o -name .vscode -o -name dist -o -name build -o -name target -o -name .pytest_cache -o -name .mypy_cache -o -name .ipynb_checkpoints \)'
FZF_EXCLUDE_FILES='! -name "*node_modules*" ! -name .DS_Store ! -name "*.pyc" ! -name "*.h" ! -name "*.log" ! -name "*.map" ! -name "*.tmp" ! -name "*.swp" ! -name "*.o" ! -name "*.class" ! -name "*.aux" ! -name "*.blg" ! -name "*.bcf" ! -name "*.run.xml" ! -name "*.out" ! -name "*.toc" ! -name "*.fls" ! -name "*.fdb_latexmk" ! -name "*.synctex.gz"'

export FZF_DEFAULT_COMMAND="find $FZF_DIRS -type d $FZF_PRUNE -prune -o -type f $FZF_EXCLUDE_FILES -print 2>/dev/null"
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_ALT_C_COMMAND="find $FZF_DIRS -type d $FZF_PRUNE -prune -o -type d -print 2>/dev/null"

# fzf open the directory of the selected file
fzf() {
    local file
    file=$(command fzf "$@")
    if [ -n "$file" ]; then
        cd "$(dirname "$file")" || return
    fi
}

# Added by LM Studio CLI (lms)
export PATH="$PATH:/Users/ugnius/.lmstudio/bin"
# End of LM Studio CLI section

# dotfiles: repo at ~/dotfiles, linked into place
alias dot='git -C $HOME/dotfiles'

# Opencode shortcut
alias oc="opencode"

