#!/bin/bash
cd ~/.dotfiles

# Clone a git repo into a directory, unless the directory already exists.
clone_if_missing() {
  local url=$1 dir=$2
  [ -e "$dir" ] || git clone --depth 1 "$url" "$dir"
}

# Linux without sudo: download the latest release binaries of starship, fzf,
# direnv, ripgrep and fd into ~/.local/bin (on PATH via common/.zshrc), and build
# stow into ~/.local. A tool that is already on PATH is skipped, so a machine
# with distro packages (Arch: pacman) keeps those. To update a tool installed
# here, delete it from ~/.local/bin and run this script again.
# On macOS these come from Homebrew.
BIN_DIR=~/.local/bin
export PATH="$BIN_DIR:$PATH"

# True if the command NAME is already installed.
have() { command -v "$1" >/dev/null; }

# Doom Emacs: the framework itself (our config is the submodule common/.config/doom).
DOOM_DIR=~/.config/.doom-emacs
clone_if_missing https://github.com/doomemacs/doomemacs.git "$DOOM_DIR"

# Doom config: a private submodule (needs the github-private ssh key).
# Only on a fresh clone: on an existing checkout, `submodule update` would reset it to the bumped commit.
if [ ! -e common/.config/doom/.git ]; then
  git submodule update --init || echo "Could not fetch the Doom config submodule; check the github-private ssh key" >&2
fi

# 42 school machines: home has a small quota; /goinfre/$USER is big, but belongs to one machine.
# Keep big folders in /goinfre and link to them from home. Home is the same on every machine,
# so on a new machine the links already exist but point nowhere: create their targets again.
link_to_goinfre() {
  local link=$1 target=$GOINFRE/$2
  if [ -L "$link" ]; then
    mkdir -p "$(readlink "$link")"
  elif [ -e "$link" ]; then
    echo "Skipping $link: a real folder, not a link to $GOINFRE" >&2
  else
    mkdir -p "$target" "$(dirname "$link")" && ln -s "$target" "$link"
  fi
}
if [ -d /goinfre ]; then
  GOINFRE=/goinfre/$USER
  link_to_goinfre ~/.cargo .cargo
  link_to_goinfre ~/.rustup .rustup
  link_to_goinfre ~/.opam .opam
  link_to_goinfre "$DOOM_DIR/.local" doom-local   # Doom's packages and env file
fi

# Print the tag of a GitHub repo's latest release, e.g. "v0.75.0".
latest_tag() {
  local url
  url=$(curl -fsSLo /dev/null -w '%{url_effective}' "https://github.com/$1/releases/latest")
  echo "${url##*/}"
}

# Download the .tar.gz at URL and move the file NAME from it (at any depth) into BIN_DIR.
install_from_tarball() {
  local name=$1 url=$2 tmp
  have "$name" && return
  echo "Installing $name from $url"
  tmp=$(mktemp -d)
  curl -fsSL "$url" | tar -xz -C "$tmp" &&
    find "$tmp" -type f -name "$name" -exec mv {} "$BIN_DIR/$name" \; &&
    chmod +x "$BIN_DIR/$name"
  rm -rf "$tmp"
}

# Download URL as the binary NAME into BIN_DIR.
install_binary() {
  local name=$1 url=$2
  have "$name" && return
  echo "Installing $name from $url"
  curl -fsSLo "$BIN_DIR/$name" "$url" && chmod +x "$BIN_DIR/$name"
}

if [ "$(uname)" = Linux ]; then
  mkdir -p "$BIN_DIR"
  case "$(uname -m)" in
    x86_64)        rust_arch=x86_64;  go_arch=amd64 ;;
    aarch64|arm64) rust_arch=aarch64; go_arch=arm64 ;;
    *) echo "Unsupported CPU: $(uname -m)" >&2; exit 1 ;;
  esac

  install_from_tarball starship \
    "https://github.com/starship/starship/releases/latest/download/starship-$rust_arch-unknown-linux-musl.tar.gz"

  fzf_version=$(latest_tag junegunn/fzf); fzf_version=${fzf_version#v}
  install_from_tarball fzf \
    "https://github.com/junegunn/fzf/releases/download/v$fzf_version/fzf-$fzf_version-linux_$go_arch.tar.gz"

  install_binary direnv \
    "https://github.com/direnv/direnv/releases/latest/download/direnv.linux-$go_arch"

  # ripgrep and fd: Doom uses them for search and file lookup
  rg_version=$(latest_tag BurntSushi/ripgrep)   # tag has no "v", e.g. 16.0.0
  install_from_tarball rg \
    "https://github.com/BurntSushi/ripgrep/releases/download/$rg_version/ripgrep-$rg_version-$rust_arch-unknown-linux-musl.tar.gz"

  fd_version=$(latest_tag sharkdp/fd)           # tag has a "v", e.g. v10.5.2
  install_from_tarball fd \
    "https://github.com/sharkdp/fd/releases/download/$fd_version/fd-$fd_version-$rust_arch-unknown-linux-musl.tar.gz"

  # uv: Python versions and tools without building them (pyenv needs gcc + dev packages)
  install_from_tarball uv \
    "https://github.com/astral-sh/uv/releases/latest/download/uv-$rust_arch-unknown-linux-musl.tar.gz"

  # Python tools that Doom's :lang python checks for (doom doctor), as "package:command".
  # pynose is the maintained fork of nose; it provides `nosetests`.
  for tool in black pytest isort pyflakes pipenv pynose:nosetests; do
    have "${tool##*:}" || uv tool install "${tool%%:*}"
  done

  # dockfmt: Dockerfile formatter for Doom's :tools docker (last release is from 2018)
  install_binary dockfmt \
    "https://github.com/jessfraz/dockfmt/releases/latest/download/dockfmt-linux-$go_arch"

  # shfmt and shellcheck: Doom's :lang sh formatting and linting
  shfmt_version=$(latest_tag mvdan/sh)          # tag has a "v", e.g. v3.14.1
  install_binary shfmt \
    "https://github.com/mvdan/sh/releases/download/$shfmt_version/shfmt_${shfmt_version}_linux_$go_arch"

  shellcheck_version=$(latest_tag koalaman/shellcheck)   # e.g. v0.11.0
  install_from_tarball shellcheck \
    "https://github.com/koalaman/shellcheck/releases/download/$shellcheck_version/shellcheck-$shellcheck_version.linux.$rust_arch.tar.gz"

  # pandoc: markdown preview in Doom and the org conversion in modules/common/misc.el
  pandoc_version=$(latest_tag jgm/pandoc)       # tag has no "v", e.g. 3.14
  install_from_tarball pandoc \
    "https://github.com/jgm/pandoc/releases/download/$pandoc_version/pandoc-$pandoc_version-linux-$go_arch.tar.gz"

  # opam: OCaml package manager
  opam_version=$(latest_tag ocaml/opam)         # tag has no "v", e.g. 2.6.1
  case "$rust_arch" in x86_64) opam_arch=x86_64 ;; aarch64) opam_arch=arm64 ;; esac
  install_binary opam \
    "https://github.com/ocaml/opam/releases/download/$opam_version/opam-$opam_version-$opam_arch-linux"

  # opam init: creates ~/.opam and builds the default OCaml switch (needs gcc and make).
  # --no-setup: common/.zshrc already sources ~/.opam/opam-init/init.zsh.
  # opam's sandbox needs bubblewrap (bwrap); without it, init runs unsandboxed.
  if [ ! -f ~/.opam/config ]; then
    opam_flags=(-y --no-setup)
    have bwrap || opam_flags+=(--disable-sandboxing)
    opam init "${opam_flags[@]}"
  fi

  # OCaml tools that Doom's :lang ocaml checks for (doom doctor); merlin provides ocamlmerlin.
  # opam skips packages that are already installed.
  if [ -f ~/.opam/config ]; then
    eval "$(opam env)"
    opam install -y ocamlformat dune utop ocp-indent merlin
  fi

  # rustup + cargo: rustup's installer needs no sudo; it installs into ~/.cargo and ~/.rustup.
  # The minimal profile skips the offline docs, which take most of the space.
  # RUSTUP_INIT_SKIP_PATH_CHECK: Fedora ships a rustc in /usr/bin; ~/.cargo/bin comes first on PATH.
  if ! have cargo && [ ! -x ~/.cargo/bin/cargo ]; then
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs |
      RUSTUP_INIT_SKIP_PATH_CHECK=yes sh -s -- -y --no-modify-path --profile minimal
  fi

  # stow: a Perl script with no binary release, so build the latest GNU release
  # into ~/.local (needs perl and make). Must run before the stow calls below.
  if ! have stow; then
    echo "Building stow into ~/.local"
    tmp=$(mktemp -d)
    curl -fsSL https://ftp.gnu.org/gnu/stow/stow-latest.tar.gz | tar -xz -C "$tmp" &&
      (cd "$tmp"/stow-*/ && ./configure --prefix="$HOME/.local" && make install)
    rm -rf "$tmp"
  fi
fi

# oh-my-zsh: cloned by hand, because its install script replaces ~/.zshrc
clone_if_missing https://github.com/ohmyzsh/ohmyzsh.git ~/.oh-my-zsh

# nvm: common/.zshrc loads it from ~/.nvm (distro packages put it elsewhere)
clone_if_missing https://github.com/nvm-sh/nvm.git ~/.nvm

# pyenv: shell scripts, no binary release; common/.zshrc loads it from ~/.pyenv
clone_if_missing https://github.com/pyenv/pyenv.git ~/.pyenv

# Linux: `pyenv install` builds Python from source, which needs gcc and -devel packages.
# Let uv download a prebuilt Python instead, and register it as a pyenv version.
if [ "$(uname)" = Linux ] && [ -z "$(ls -A ~/.pyenv/versions 2>/dev/null)" ]; then
  mkdir -p ~/.pyenv/versions
  uv python install &&
    py=$(uv python find --managed-python) &&
    ver=$("$py" -c 'import platform; print(platform.python_version())') &&
    ln -s "$(dirname "$(dirname "$py")")" ~/.pyenv/versions/"$ver"
fi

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

# Doom: download its packages and write its env file, on a fresh machine only (no packages yet).
# Runs after stow: the env file copies the PATH of an interactive zsh, so cargo, opam, ... are in it.
if [ ! -d "$DOOM_DIR/.local/straight" ]; then
  "$DOOM_DIR/bin/doom" sync --env
fi

# macOS: the LaunchAgent that starts the Doom Emacs daemon at login.
# Copied, not stowed: launchd may skip symlinked plists.
# After editing launchd/gnu.emacs.daemon.plist, run this script again.
if [ "$(uname)" = Darwin ]; then
  cp launchd/gnu.emacs.daemon.plist ~/Library/LaunchAgents/
fi
