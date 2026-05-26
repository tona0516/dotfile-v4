#!/usr/bin/env zsh

echo "Checking prerequisites..."
commands=(zsh git curl vim)
for cmd in "${commands[@]}"; do
    if ! command -v $cmd > /dev/null 2>&1; then
        echo "Error: $cmd is not installed. Please install it and try again."
        exit 1
    fi
done

echo "Creating configuration directories..."
mkdir -p "$HOME/.config/mise"

echo "Creating symbolic links..."
homefiles=(inputrc zshrc vimrc)
for file in "${homefiles[@]}"; do
    ln -sf "$PWD/$file" "$HOME/.$file"
done
configfiles=(starship.toml mise/config.toml)
for file in "${configfiles[@]}"; do
    ln -sf "$PWD/config/$file" "$HOME/.config/$file"
done

echo "Installing mise..."
# https://mise.jdx.dev/
curl https://mise.run | sh
$HOME/.local/bin/mise install

echo "Installing Homebrew..."
# https://brew.sh/ja/
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

echo "Installing Starship..."
# https://starship.rs/ja-JP/
curl -sS https://starship.rs/install.sh | sh

echo "Installing vim-plug"
# https://github.com/junegunn/vim-plug
curl -fLo ~/.vim/autoload/plug.vim --create-dirs https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
vim +PlugInstall +qa

echo "Installation complete!"
echo "Please restart your terminal or run 'exec zsh -l' to apply the changes."