#!/usr/bin/env bash

set -e

# clone a git repo only if the target directory does not exist yet (keeps re-runs working)
clone_if_missing() {
    local url="$1" target="$2"
    shift 2
    if [ ! -d "$target" ]; then
        git clone "$@" "$url" "$target"
    fi
}

# install brew: https://brew.sh/
if ! command -v brew > /dev/null; then
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
# brew is not on the PATH of this script right after installing it (Apple Silicon: /opt/homebrew)
if [ -x /opt/homebrew/bin/brew ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
elif [ -x /usr/local/bin/brew ]; then
    eval "$(/usr/local/bin/brew shellenv)"
fi

brew install jq tmux direnv rtk asdf

# install powerline fonts for the terminal prompt
fonts_dir=$(mktemp -d)
git clone https://github.com/powerline/fonts.git --depth=1 "$fonts_dir"
(cd "$fonts_dir" && ./install.sh)
rm -rf "$fonts_dir"

# install vundle (vim package manager)
clone_if_missing https://github.com/VundleVim/Vundle.vim.git ~/.vim/bundle/Vundle.vim

# install tmux plugin manager
clone_if_missing https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm

# install oh-my-zsh
if [ ! -d ~/.oh-my-zsh ]; then
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
fi

# applying the configs, especially useful because oh-my-zsh overwrites stuff
make apply-configurations

# install vim plugins (after config copied)
vim +PluginInstall +qall

echo "What else to install manually: Docker"
echo ""
