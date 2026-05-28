# カスタム PATH
export GOPATH="$HOME/go"

path_prepend() {
    local dir="$1"
    [[ -d "$dir" ]] || return
    [[ ":$PATH:" == *":$dir:"* ]] && return
    export PATH="$dir:$PATH"
}

path_prepend "$GOPATH/bin"
path_prepend "$HOME/.local/bin"
path_prepend "$HOME/Library/Android/sdk/platform-tools"
path_prepend "$HOME/Library/Android/sdk/emulator"

# macOS の Homebrew
if [ -x /opt/homebrew/bin/brew ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# Linux の Homebrew
if [ -x /home/linuxbrew/.linuxbrew/bin/brew ]; then
    eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
fi

# fzf 設定
export FZF_DEFAULT_OPTS="--height 40% --reverse"

# Zsh オプション
setopt extended_glob # 高機能なワイルドカード展開を使用する
setopt auto_list # 補完候補を一覧表示
setopt auto_menu # TAB で順に補完候補を切り替え
setopt list_packed # 候補が多い場合は詰めて表示
setopt list_types # 補完候補一覧でファイルの種別を識別マーク表示(ls -F の記号)
setopt hist_ignore_dups # 重複する履歴は無視
setopt share_history # 履歴を共有
setopt hist_reduce_blanks # ヒストリに保存するときに余分なスペースを削除する
setopt extended_history # 履歴ファイルにzsh の開始・終了時刻を記録する
setopt hist_ignore_all_dups # 重複するコマンドは古い方を削除する
setopt interactive_comments # コメントを使えるようにする
setopt no_flow_control # フロー制御を無効にする
setopt ignore_eof # Ctrl+d無効
setopt no_beep # ビープ音を無効にする
setopt no_hist_beep # ビープ音を無効にする
setopt no_list_beep  # ビープ音を無効にする
setopt auto_param_keys #変数名を補完する
setopt auto_resume # サスペンド中のプロセスと同じコマンド名を実行した場合はリジュームする
setopt brace_ccl # echo {a-z}などを使えるようにする

unsetopt glob_dots #"*" にドットファイルをマッチ

# ロケール設定
export LANG=ja_JP.UTF-8

# 履歴設定
HISTFILE=$HOME/.zsh_history
HISTSIZE=1000000
SAVEHIST=1000000

# 補完候補を一覧表示したとき、Tabや矢印で選択できるように
# zstyle ':completion:*:default' menu select=1

# 補完候補の色づけ
export LSCOLORS=gxfxcxdxbxegedabagacag # macOS 用
export LS_COLORS='di=36:ln=35:so=32:pi=33:ex=31:bd=46;34:cd=43;34:su=41;30:sg=46;30:tw=42;30:ow=43;30' # Linux 用
zstyle ':completion:*:default' list-colors ${(s.:.)LS_COLORS}

# 大文字小文字を区別しない
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'

# emacsキーバインド
bindkey -e

# 関数
is_macos() {
    if [[ "$(uname -s)" == "Darwin" ]]; then
        return 0
    else
        return 1
    fi
}

vim-modified() {
    local FILE=$(git status --porcelain | awk '{print $2}' | fzf +m)
    if [ -n "$FILE" ]; then
        "${EDITOR:-vim}" "$FILE"
    fi
}

# エイリアス
is_macos && alias ls='ls -G -F' || alias ls='ls --color=auto -F'
alias ll='ls -lh'
alias lla='ls -lha'
alias sl='ls'
alias h='hostname'
alias git='noglob git'
alias gb='git branch'
alias gs='git status'
alias gl="git log --pretty='format:%C(yellow)%h %C(cyan)%an %C(green)%cd %C(reset)%s %C(red)%d' --date=short"
alias gll='glo' # forgit プラグインのエイリアス
alias gd='git diff'
alias gdd='git diff --cached'
alias groot='cd-gitroot'
alias ssh='ssh -A'
alias rezsh='source $HOME/.zshrc'
alias ..='cd ..'
alias ...='cd ../..'
alias sudo-vim='sudo -E vim'
alias psa="ps aux"
alias psg="ps aux | grep "
alias df='df -h'
alias url-encode='python3 -c "import sys, urllib.parse as parse; print(parse.quote(sys.argv[1]));"'
alias url-decode='python3 -c "import sys, urllib.parse as parse; print(parse.unquote(sys.argv[1]));"'
alias base64-urlsafe-encode='python3 -c "import sys,base64; print(base64.urlsafe_b64encode(sys.argv[1].encode()).decode());"'
alias base64-urlsafe-decode='python3 -c "import sys,base64; print(base64.urlsafe_b64decode(sys.argv[1].encode()).decode());"'
alias random-generate='python3 -c "import sys,random,string; print(\"\".join([random.choice(string.ascii_letters + string.digits) for n in range(int(sys.argv[1]))]));"'

# mise
eval "$(mise activate zsh)"

# Antidote
if command -v brew > /dev/null 2>&1; then
    antidote_path="$(brew --prefix)/opt/antidote/share/antidote/antidote.zsh"
    if [ -f "$antidote_path" ]; then
        source "$antidote_path"
        antidote load
    fi
fi

# zoxide
if command -v zoxide > /dev/null 2>&1; then
    eval "$(zoxide init zsh)"
fi
# Ctrl+D で fzf を使ったインタラクティブなディレクトリ選択
bindkey '^D' _zoxide_zi_widget
# zoxide の zi コマンドをウィジェットとして登録
_zoxide_zi_widget() {
  local dir
  dir=$(zoxide query --list --score | sort -rn | awk '{print $2}' | fzf --preview 'ls {}') && cd "$dir"
  zle reset-prompt
}
zle -N _zoxide_zi_widget

# Starship
# 注意: 最後に実行する
eval "$(starship init zsh)"