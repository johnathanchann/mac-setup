#!/bin/bash
# Mac Dev Environment Bootstrap (No sudo required)
# Usage: curl -fsSL https://raw.githubusercontent.com/johnathanchann/mac-setup/main/setup.sh | bash

set -e

echo "=============================="
echo "  Mac Dev Environment Setup"
echo "  (No sudo required)"
echo "=============================="
echo ""

# --- Homebrew (user-local install to ~/homebrew) ---
if ! command -v brew &>/dev/null; then
    echo "[1/6] Installing Homebrew to ~/homebrew..."
    mkdir -p ~/homebrew
    curl -fsSL https://github.com/Homebrew/brew/tarball/master | tar xz --strip-components 1 -C ~/homebrew
else
    echo "[1/6] Homebrew already installed, skipping..."
fi

# Add brew to PATH for this session and permanently
export PATH="$HOME/homebrew/bin:$PATH"
if ! grep -q 'homebrew/bin' ~/.zprofile 2>/dev/null; then
    echo 'export PATH="$HOME/homebrew/bin:$PATH"' >> ~/.zprofile
fi
if ! grep -q 'homebrew/bin' ~/.bashrc 2>/dev/null; then
    echo 'export PATH="$HOME/homebrew/bin:$PATH"' >> ~/.bashrc
fi

# --- Core tools via Homebrew ---
echo "[2/6] Installing core tools (gh, node, python)..."
brew install gh node python 2>/dev/null || brew upgrade gh node python 2>/dev/null || true

# --- Git config ---
echo "[3/6] Configuring git..."
read -p "Git name (e.g. John Chan): " GIT_NAME
read -p "Git email: " GIT_EMAIL
git config --global user.name "$GIT_NAME"
git config --global user.email "$GIT_EMAIL"

# --- SSH key ---
echo "[4/6] Setting up SSH key..."
if [ ! -f ~/.ssh/id_ed25519 ]; then
    ssh-keygen -t ed25519 -C "github" -f ~/.ssh/id_ed25519 -N ""
    echo ""
    echo "========================================="
    echo "  Your SSH public key (copy this):"
    echo "========================================="
    cat ~/.ssh/id_ed25519.pub
    echo "========================================="
    echo ""
    echo "Add it here: https://github.com/settings/ssh/new"
    read -p "Press Enter after adding the key to GitHub..."
else
    echo "SSH key already exists, skipping..."
fi

# --- GitHub CLI auth ---
echo "[5/6] Authenticating GitHub CLI..."
if ! gh auth status &>/dev/null; then
    gh auth login --git-protocol ssh --web
else
    echo "Already authenticated, skipping..."
fi

# --- Verify ---
echo "[6/6] Verifying setup..."
echo ""
echo "  Homebrew: $(brew --version | head -1)"
echo "  Node:     $(node -v)"
echo "  npm:      $(npm -v)"
echo "  Python:   $(python3 --version)"
echo "  Git:      $(git --version)"
echo "  gh:       $(gh --version | head -1)"
echo "  SSH:      $(ssh -T git@github.com 2>&1 | head -1)"
echo ""
echo "=============================="
echo "  All done! You're ready to go."
echo "=============================="
