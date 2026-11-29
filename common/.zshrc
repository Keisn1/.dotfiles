# Shared zsh config (Mac and Linux).
# Platform parts:  ~/.zshrc.darwin / ~/.zshrc.linux (stowed from darwin/ and linux/).
# Private parts:   ~/.zshrc.local (not tracked; work settings live there).

# If you come from bash you might have to change your $PATH.
# export PATH=$HOME/bin:/usr/local/bin:$PATH

# Path to your oh-my-zsh installation.
export ZSH="$HOME/.oh-my-zsh"
# Our own aliases and plugins, stowed from common/.config/zsh/custom.
ZSH_CUSTOM="$HOME/.config/zsh/custom"

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time oh-my-zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
# ZSH_THEME="robbyrussell"

# Set list of themes to pick from when loading at random
# Setting this variable when ZSH_THEME=random will cause zsh to load
# a theme from this variable instead of looking in $ZSH/themes/
# If set to an empty array, this variable will have no effect.
# ZSH_THEME_RANDOM_CANDIDATES=( "robbyrussell" "agnoster" )

# Update mode
zstyle ':omz:update' mode auto # update automatically without asking

export PATH="$HOME/.config/.doom-emacs/bin:$PATH"
export PATH="/usr/local/go/bin:$PATH"
export PATH="$HOME/go/bin:$PATH"

# rust (rustup puts cargo, rustc, ... into ~/.cargo/bin)
[ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"

export PYENV_ROOT="$HOME/.pyenv"
[[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
command -v pyenv >/dev/null && eval "$(pyenv init - zsh)"

# Plugins
plugins=(
    git
    zsh-autosuggestions
    archlinux
    colored-man-pages
    # zsh-vi-mode
    dotenv
    firewalld
)
# docker plugins run `docker` at shell start; on Fedora that is podman's
# stand-in, which prints a notice every time. So load them on macOS only.
[[ "$(uname)" = Darwin ]] && plugins+=(docker docker-compose)

source $ZSH/oh-my-zsh.sh

# Starship
eval "$(starship init zsh)"

# Platform-specific settings (fzf, emacsclient path, ...)
case "$(uname)" in
  Darwin) [ -f ~/.zshrc.darwin ] && source ~/.zshrc.darwin ;;
  Linux)  [ -f ~/.zshrc.linux ]  && source ~/.zshrc.linux ;;
esac

# Path
PATH=$PATH:$HOME/.config/.doom-emacs/bin
PATH=$PATH:$HOME/.local/bin
PATH=$PATH:$HOME/go/bin

# opening stuff with emacs (EDITOR/VISUAL are set in the platform file)
export ALTERNATE_EDITOR="vim"

# nvm
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"                   # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion" # This loads nvm bash_completion

# direnv
eval "$(direnv hook zsh)"

# JackCompiler from the project
alias JackCompilerProject='~/workspace/from-nand-to-tetris/nand2tetris/tools/JackCompiler.sh'

alias cl='python3 $HOME/workspace/claude-skillz/claude-launcher/claude-launcher.py'

# BEGIN opam configuration
# This is useful if you're using opam as it adds:
#   - the correct directories to the PATH
#   - auto-completion for the opam binary
# This section can be safely removed at any time if needed.
[[ ! -r "$HOME/.opam/opam-init/init.zsh" ]] || source "$HOME/.opam/opam-init/init.zsh" >/dev/null 2>/dev/null
# END opam configuration

# for esp toolchain
alias get_lx106='export PATH="$PATH:$HOME/esp/xtensa-lx106-elf/bin"'

# Work-only settings (Qonto docker/ECR, Jamf OpenCode telemetry); kept out of the repo.
[ -f ~/.zshrc.local ] && source ~/.zshrc.local
export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/.local/bin:$PATH"


# >>> edgee launch aliases >>>
case ":$PATH:" in
  *":$HOME/.edgee/bin:"*) ;;
  *) export PATH="$HOME/.edgee/bin:$PATH" ;;
esac
# <<< edgee launch aliases <<<
