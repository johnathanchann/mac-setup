#!/bin/bash
# Mac Dev Environment Bootstrap (No sudo required, fully automated)
# Usage: curl -fsSL https://raw.githubusercontent.com/johnathanchann/mac-setup/main/setup.sh | bash

set -e

echo "=============================="
echo "  Mac Dev Environment Setup"
echo "  (No sudo required)"
echo "=============================="
echo ""

# --- Miniconda (user-local) ---
if ! command -v conda &>/dev/null; then
    echo "[1/8] Installing Miniconda to ~/miniconda..."
    curl -fsSL https://repo.anaconda.com/miniconda/Miniconda3-latest-MacOSX-arm64.sh -o /tmp/miniconda.sh
    bash /tmp/miniconda.sh -b -p "$HOME/miniconda"
    rm /tmp/miniconda.sh
    eval "$("$HOME/miniconda/bin/conda" shell.bash hook)"
    "$HOME/miniconda/bin/conda" init zsh
    "$HOME/miniconda/bin/conda" init bash
else
    echo "[1/8] Miniconda already installed, skipping..."
    eval "$(conda shell.bash hook)"
fi

export PATH="$HOME/miniconda/bin:$PATH"

# --- Core packages via conda ---
echo "[2/8] Installing Node.js via conda..."
conda install -y nodejs -c conda-forge

echo "[3/8] Installing Anthropic SDK (pip)..."
pip install anthropic

# --- Homebrew (user-local for gh) ---
if ! command -v brew &>/dev/null; then
    echo "[4/8] Installing Homebrew to ~/homebrew..."
    mkdir -p ~/homebrew
    curl -fsSL https://github.com/Homebrew/brew/tarball/master | tar xz --strip-components 1 -C ~/homebrew
else
    echo "[4/8] Homebrew already installed, skipping..."
fi

export PATH="$HOME/homebrew/bin:$PATH"
if ! grep -q 'homebrew/bin' ~/.zprofile 2>/dev/null; then
    echo 'export PATH="$HOME/homebrew/bin:$PATH"' >> ~/.zprofile
fi

# --- GitHub CLI ---
echo "[5/8] Installing GitHub CLI..."
brew install gh 2>/dev/null || brew upgrade gh 2>/dev/null || true

# --- Claude Code CLI ---
echo "[6/8] Installing Claude Code CLI..."
npm install -g @anthropic-ai/claude-code

# --- Git config (auto-detect or defaults) ---
echo "[7/8] Configuring git..."
if [ -z "$(git config --global user.name)" ]; then
    # Use macOS account full name as default
    DEFAULT_NAME=$(id -F 2>/dev/null || echo "")
    if [ -n "$DEFAULT_NAME" ]; then
        git config --global user.name "$DEFAULT_NAME"
        echo "  Git name set to: $DEFAULT_NAME"
    fi
fi
if [ -z "$(git config --global user.email)" ]; then
    # Use macOS username + noreply as placeholder
    DEFAULT_EMAIL="$(whoami)@users.noreply.github.com"
    git config --global user.email "$DEFAULT_EMAIL"
    echo "  Git email set to: $DEFAULT_EMAIL (change later with: git config --global user.email you@example.com)"
fi

# --- SSH key + GitHub auth ---
echo "[8/8] Setting up SSH & GitHub auth..."
if [ ! -f ~/.ssh/id_ed25519 ]; then
    ssh-keygen -t ed25519 -C "github" -f ~/.ssh/id_ed25519 -N ""
    echo ""
    echo "SSH key generated. Adding to GitHub via CLI..."
    # Auto-add SSH key to GitHub if authenticated
    if gh auth status &>/dev/null; then
        gh ssh-key add ~/.ssh/id_ed25519.pub --title "$(hostname)-$(date +%Y%m%d)"
        echo "SSH key added to GitHub automatically."
    else
        echo "========================================="
        echo "  Your SSH public key:"
        echo "========================================="
        cat ~/.ssh/id_ed25519.pub
        echo "========================================="
        echo "Add it here: https://github.com/settings/ssh/new"
        echo "(Or run: gh auth login && gh ssh-key add ~/.ssh/id_ed25519.pub)"
    fi
else
    echo "SSH key already exists, skipping..."
fi

if ! gh auth status &>/dev/null; then
    echo ""
    echo "Logging into GitHub (this opens your browser)..."
    gh auth login --git-protocol ssh --web
    # After auth, auto-add SSH key if it wasn't added yet
    if ! gh ssh-key list 2>/dev/null | grep -q "$(cat ~/.ssh/id_ed25519.pub | awk '{print $2}')"; then
        gh ssh-key add ~/.ssh/id_ed25519.pub --title "$(hostname)-$(date +%Y%m%d)"
        echo "SSH key added to GitHub automatically."
    fi
else
    echo "Already authenticated with GitHub CLI."
fi

# --- Verify ---
echo ""
echo "=============================="
echo "  Setup Complete!"
echo "=============================="
echo "  Conda:   $(conda --version 2>&1)"
echo "  Python:  $(python3 --version 2>&1)"
echo "  Node:    $(node -v 2>&1)"
echo "  npm:     $(npm -v 2>&1)"
echo "  Git:     $(git --version 2>&1)"
echo "  gh:      $(gh --version 2>&1 | head -1)"
echo "  Claude:  $(claude --version 2>&1 || echo 'installed (restart shell to use)')"
echo "  SSH:     $(ssh -T git@github.com 2>&1 | head -1)"
echo "=============================="
echo ""
echo "NOTE: Run 'source ~/.zprofile' or restart your terminal to use all tools."
echo "Then run 'claude' to start Claude Code."
