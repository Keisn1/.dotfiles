#!/bin/bash
cd ~/.dotfiles

# Clone a git repo into a directory, unless the directory already exists.
clone_if_missing() {
  local url=$1 dir=$2
  [ -e "$dir" ] || git clone --depth 1 "$url" "$dir"
}

# chemacs2: lets Emacs pick a profile from ~/.emacs-profiles.el (stowed from common/)
clone_if_missing https://github.com/plexus/chemacs2.git ~/.emacs.d

# oh-my-zsh plugin, loaded from ZSH_CUSTOM (see common/.zshrc); not tracked in this repo
clone_if_missing https://github.com/zsh-users/zsh-autosuggestions.git \
  ~/.dotfiles/common/.config/zsh/custom/plugins/zsh-autosuggestions

stow -t ~ common

case "$(uname)" in
  Darwin) stow -t ~ darwin ;;
  Linux)  stow -t ~ linux ;;
esac
