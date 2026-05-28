#!/bin/zsh

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")" && pwd)"
BREW_PATH_MACOS="/opt/homebrew/bin/brew"
BREW_PATH_LINUX="/home/linuxbrew/.linuxbrew/bin/brew"
REQUIRED_COMMANDS=(
    zsh
    git
    curl
    vim
)
HOME_DOTFILES=(
    inputrc
    zshrc
    vimrc
    zsh_plugins.txt
)
CONFIG_DOTFILES=(
    starship.toml
    mise/config.toml
)

error_exit() {
    echo "Error: $1" >&2
    exit 1
}

require_commands() {
    echo "Checking prerequisites..."

    for cmd in "${REQUIRED_COMMANDS[@]}"; do
        if ! command -v "$cmd" > /dev/null 2>&1; then
            error_exit "$cmd is not installed. Please install it and try again."
        fi
    done
}

create_symlink() {
    local src="$1"
    local dst="$2"

    mkdir -p "$(dirname "$dst")"
    ln -sf "$src" "$dst"
}

link_dotfiles() {
    echo "Creating symbolic links..."

    for file in "${HOME_DOTFILES[@]}"; do
        create_symlink "$REPO_ROOT/$file" "$HOME/.$file"
    done

    for file in "${CONFIG_DOTFILES[@]}"; do
        create_symlink "$REPO_ROOT/config/$file" "$HOME/.config/$file"
    done
}

install_homebrew_if_needed() {
    if command -v brew > /dev/null 2>&1; then
        return
    fi

    echo "Homebrew is not installed. Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
}

find_brew() {
    if command -v brew > /dev/null 2>&1; then
        command -v brew
    elif [ -x "$BREW_PATH_MACOS" ]; then
        echo "$BREW_PATH_MACOS"
    elif [ -x "$BREW_PATH_LINUX" ]; then
        echo "$BREW_PATH_LINUX"
    else
        return 1
    fi
}

install_brew_packages() {
    echo "Installing packages from Brewfile..."
    
    brew_bin="$(find_brew)" || error_exit "Homebrew installation failed. Please check the output above for details."
    "$brew_bin" bundle --file="$REPO_ROOT/Brewfile"
}

install_vim_plug() {
    echo "Installing vim-plug"
    
    curl -fLo "$HOME/.vim/autoload/plug.vim" --create-dirs https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
    vim +PlugInstall +qa
}

main() {
    require_commands
    link_dotfiles
    install_homebrew_if_needed
    install_brew_packages
    install_vim_plug

    echo "Installation complete!"
    echo "Please restart your terminal or run 'exec zsh -l' to apply the changes."
}

main