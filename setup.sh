#!/bin/bash

# Dotfiles setup script for macOS
# Installs tools, symlinks configs, and gets a fresh Mac ready.

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

info()    { echo -e "${BLUE}[INFO]${NC} $1"; }
ok()      { echo -e "${GREEN}[OK]${NC} $1"; }
warn()    { echo -e "${YELLOW}[WARN]${NC} $1"; }
err()     { echo -e "${RED}[ERROR]${NC} $1"; }

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LINK_ONLY=false
if [[ "${1:-}" == "--link" ]]; then
    LINK_ONLY=true
fi

if [[ "$OSTYPE" != darwin* ]]; then
    err "This script is for macOS only."
    exit 1
fi

# ── Helpers ────────────────────────────────────────────────────────

backup_and_link() {
    local src="$1" dest="$2"
    if [[ -e "$dest" ]] && [[ ! -L "$dest" ]]; then
        local bak
        bak="${dest}.backup.$(date +%Y%m%d_%H%M%S)"
        warn "Backing up $dest -> $bak"
        mv "$dest" "$bak"
    elif [[ -L "$dest" ]]; then
        rm "$dest"
    fi
    ln -s "$src" "$dest"
    ok "Linked $(basename "$dest")"
}

if ! $LINK_ONLY; then
# ── 1. Homebrew ────────────────────────────────────────────────────

info "Checking Homebrew..."
if ! command -v brew &>/dev/null; then
    info "Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    if [[ "$(uname -m)" == "arm64" ]]; then
        eval "$(/opt/homebrew/bin/brew shellenv)"
    else
        eval "$(/usr/local/bin/brew shellenv)"
    fi
else
    ok "Homebrew already installed"
fi

# ── 2. Brew packages ──────────────────────────────────────────────

FORMULAE=(
    eza
    gh
    git-lfs
    openssl
    pyenv
    readline
    sqlite3
    tmux
    uv
    xz
    zlib
)

CASKS=(
    font-hack-nerd-font
    font-ibm-plex-mono
    kitty
)

info "Installing brew formulae..."
for pkg in "${FORMULAE[@]}"; do
    if brew list "$pkg" &>/dev/null; then
        ok "$pkg (already installed)"
    else
        info "Installing $pkg..."
        brew install "$pkg"
    fi
done

info "Installing brew casks..."
for cask in "${CASKS[@]}"; do
    if brew list --cask "$cask" &>/dev/null; then
        ok "$cask (already installed)"
    else
        info "Installing $cask..."
        brew install --cask "$cask" || warn "$cask already exists, skipping"
    fi
done

# ── 3. Oh My Zsh + plugins + themes ──────────────────────────────

info "Setting up Oh My Zsh..."
if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
    # The installer writes a template .zshrc into $ZDOTDIR when none exists (KEEP_ZSHRC
    # only protects an existing one). Point it at a throwaway dir; ours is linked below.
    ZSH="$HOME/.oh-my-zsh" ZDOTDIR="$(mktemp -d)" sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
    ok "Oh My Zsh installed"
else
    ok "Oh My Zsh already installed"
fi

OMZ_CUSTOM="$HOME/.oh-my-zsh/custom"

# Pinned versions — update these when you want to upgrade
clone_pinned() {
    local name="$1" url="$2" tag="$3" dest="$4"
    if [[ ! -d "$dest" ]]; then
        info "Installing $name@$tag..."
        git clone --quiet --branch "$tag" --depth=1 "$url" "$dest"
        ok "$name@$tag installed"
    else
        ok "$name already installed"
    fi
}

clone_pinned zsh-autosuggestions https://github.com/zsh-users/zsh-autosuggestions \
    v0.7.1 "$OMZ_CUSTOM/plugins/zsh-autosuggestions"
clone_pinned zsh-syntax-highlighting https://github.com/zsh-users/zsh-syntax-highlighting \
    0.8.0 "$OMZ_CUSTOM/plugins/zsh-syntax-highlighting"
clone_pinned powerlevel10k https://github.com/romkatv/powerlevel10k.git \
    v1.20.0 "$OMZ_CUSTOM/themes/powerlevel10k"

fi # end LINK_ONLY guard for sections 1-3

# ── 4. Symlink home dotfiles ─────────────────────────────────────

info "Linking home dotfiles..."
for file in .zshrc .zprofile .p10k.zsh .vimrc; do
    backup_and_link "$DOTFILES_DIR/home/$file" "$HOME/$file"
done

if ! $LINK_ONLY; then
# ── 5. Git config from template ──────────────────────────────────

info "Setting up .gitconfig..."
existing_name="$(git config --global user.name 2>/dev/null || echo '')"
existing_email="$(git config --global user.email 2>/dev/null || echo '')"

read -rp "Git user name [$existing_name]: " git_name
git_name="${git_name:-$existing_name}"

read -rp "Git email [$existing_email]: " git_email
git_email="${git_email:-$existing_email}"

if [[ -f "$HOME/.gitconfig" ]] && [[ ! -L "$HOME/.gitconfig" ]]; then
    mv "$HOME/.gitconfig" "$HOME/.gitconfig.backup.$(date +%Y%m%d_%H%M%S)"
fi

sed "s/{{USER_NAME}}/$git_name/g; s/{{USER_EMAIL}}/$git_email/g" \
    "$DOTFILES_DIR/home/.gitconfig.template" > "$HOME/.gitconfig"
ok ".gitconfig generated"
fi # end LINK_ONLY guard for section 5

# ── 6. Symlink config directories ────────────────────────────────

info "Linking config directories..."
mkdir -p "$HOME/.config"
for dir in kitty git rex; do
    backup_and_link "$DOTFILES_DIR/config/$dir" "$HOME/.config/$dir"
done

# leaf: init.lua loads its Rex plugin, so Rex's config errors without it.
# The official installer pulls from github.com/DeepanshuMishraa/leaf releases
# and checks the download against the release's SHA256SUMS before installing.
# Installed to ~/.local/bin because that's the path init.lua points at.
LEAF="$HOME/.local/bin/leaf"
if [[ ! -x "$LEAF" ]]; then
    info "Installing leaf..."
    curl --proto '=https' --tlsv1.2 -fsSL https://leaf.dipxsy.app | LEAF_INSTALL_DIR="$HOME/.local/bin" sh
fi
if [[ ! -d "$DOTFILES_DIR/config/rex/plugins/leaf" ]]; then
    "$LEAF" rex install
fi
ok "leaf $("$LEAF" version | awk '{print $2}') installed"

# Rex app settings (theme, font, tabs) live in macOS preferences, not ~/.config/rex
if pgrep -xq Rex; then
    warn "Rex is running: quit it, then run config/rex/settings.sh apply"
else
    "$DOTFILES_DIR/config/rex/settings.sh" apply
fi

# Claude Code global instructions: link the file only, not ~/.claude
# (that directory holds sessions, credentials and caches)
mkdir -p "$HOME/.claude"
backup_and_link "$DOTFILES_DIR/claude/CLAUDE.md" "$HOME/.claude/CLAUDE.md"

# gh config — copy file only, not the directory (hosts.yml contains auth tokens)
mkdir -p "$HOME/.config/gh"
cp "$DOTFILES_DIR/config/gh/config.yml" "$HOME/.config/gh/config.yml"
ok "Copied gh config.yml"

# ── 7. Install wt command ────────────────────────────────────────

info "Installing wt command..."
mkdir -p "$HOME/.local/bin"
backup_and_link "$DOTFILES_DIR/bin/wt" "$HOME/.local/bin/wt"

if ! $LINK_ONLY; then
# ── 8. Python via pyenv ──────────────────────────────────────────

info "Setting up pyenv global Python..."
eval "$(pyenv init -)"
PYTHON_VERSION="3.13.3"
if pyenv versions --bare | grep -q "^${PYTHON_VERSION}$"; then
    ok "Python $PYTHON_VERSION already installed"
else
    info "Installing Python $PYTHON_VERSION via pyenv..."
    pyenv install "$PYTHON_VERSION"
    ok "Python $PYTHON_VERSION installed"
fi
pyenv global "$PYTHON_VERSION"
ok "pyenv global set to $PYTHON_VERSION"

# ── 9. Google Cloud SDK (optional) ───────────────────────────────

if [[ ! -d "$HOME/google-cloud-sdk" ]]; then
    echo ""
    read -rp "Install Google Cloud SDK? [y/N]: " install_gcloud
    if [[ "$install_gcloud" =~ ^[Yy]$ ]]; then
        curl https://sdk.cloud.google.com | bash -s -- --disable-prompts
        ok "Google Cloud SDK installed"
    else
        info "Skipping Google Cloud SDK (install later: curl https://sdk.cloud.google.com | bash)"
    fi
else
    ok "Google Cloud SDK already installed"
fi
fi # end LINK_ONLY guard for sections 8-9

# ── Done ──────────────────────────────────────────────────────────

echo ""
if $LINK_ONLY; then
    echo -e "${GREEN}Symlinks updated.${NC} Run 'exec zsh' to reload your shell."
else
    echo -e "${GREEN}Setup complete!${NC} Restart your terminal (or run 'exec zsh -l')."
fi
