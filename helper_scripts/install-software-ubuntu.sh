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

sudo apt update
# basic utilities
sudo apt install -y \
    zsh curl sysstat jq vim git tmux fonts-powerline xsel ncdu htop dmenu direnv sqlite3 make \
    gnome-browser-connector
# packages to build python
sudo apt install -y --no-install-recommends \
    build-essential zlib1g-dev libncurses-dev libgdbm-dev libnss3-dev libssl-dev \
    libreadline-dev libffi-dev wget python3-dev libsqlite3-dev libbz2-dev llvm xz-utils tk-dev \
    libxml2-dev libxmlsec1-dev liblzma-dev

sudo apt upgrade -y
sudo apt autoremove -y

# install vundle (vim package manager)
clone_if_missing https://github.com/VundleVim/Vundle.vim.git ~/.vim/bundle/Vundle.vim

# install tmux plugin manager
clone_if_missing https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm

# install asdf version manager (a single Go binary since v0.16)
mkdir -p ~/.local/bin
asdf_version=$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://github.com/asdf-vm/asdf/releases/latest | sed 's|.*/||')
asdf_arch=$(dpkg --print-architecture)
curl -fsSL "https://github.com/asdf-vm/asdf/releases/download/${asdf_version}/asdf-${asdf_version}-linux-${asdf_arch}.tar.gz" |
    tar -xz -C ~/.local/bin asdf

# install oh-my-zsh
if [ ! -d ~/.oh-my-zsh ]; then
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
fi

# make zsh the login shell
zsh_path=$(command -v zsh)
if [ "$(getent passwd "$USER" | cut -d: -f7)" != "$zsh_path" ]; then
    sudo chsh -s "$zsh_path" "$USER"
fi

# applying the configs, especially useful because oh-my-zsh overwrites stuff
make apply-configurations

# install vim plugins (after config copied)
vim +PluginInstall +qall

echo "What else to install manually: Docker"
echo ""
