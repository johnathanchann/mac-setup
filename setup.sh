#!/bin/bash
# Mac Dev Environment Bootstrap (No sudo required)
# Usage: curl -fsSL https://raw.githubusercontent.com/johnathanchann/mac-setup/main/setup.sh | bash

set -e

echo "=============================="
echo "  Mac Dev Environment Setup"
echo "  (No sudo required)"
echo "=============================="
echo ""

# --- Miniconda (user-local) ---
if ! command -v conda &>/dev/null; then
    echo "[1/7] Installing Miniconda to ~/miniconda..."
    curl -fsSL https://repo.anaconda.com/miniconda/Miniconda3-latest-MacOSX-arm64.sh -o /tmp/miniconda.sh
    bash /tmp/miniconda.sh -b -p "$HOME/miniconda"
    rm /tmp/miniconda.sh
    eval "$("$HOME/miniconda/bin/conda" shell.bash hook)"
    "$HOME/miniconda/bin/conda" init zsh
    "$HOME/miniconda/bin/conda" init bash
else
    echo "[1/7] Miniconda already installed, skipping..."
    eval "$(conda shell.bash hook)"
fi

export PATH="$HOME/miniconda/bin:$PATH"

# --- Core packages via conda ---
echo "[2/7] Installing Node.js via conda..."
conda install -y nodejs -c conda-forge

echo "[3/7] Installing Anthropic SDK (pip)..."
pip install anthropic

# --- Homebrew (user-local for gh) ---
if ! command -v brew &>/dev/null; then
    echo "[4/7] Installing Homebrew to ~/homebrew..."
    mkdir -p ~/homebrew
    curl -fsSL https://github.com/Homebrew/brew/tarball/master | tar xz --strip-components 1 -C ~/homebrew
else
    echo "[4/7] Homebrew already installed, skipping..."
fi

export PATH="$HOME/homebrew/bin:$PATH"
if ! grep -q 'homebrew/bin' ~/.zprofile 2>/dev/null; then
    echo 'export PATH="$HOME/homebrew/bin:$PATH"' >> ~/.zprofile
fi

# --- GitHub CLI ---
echo "[5/7] Installing GitHub CLI..."
brew install gh 2>/dev/null || brew upgrade gh 2>/dev/null || true

# --- Git config ---
echo "[6/7] Configuring git..."
read -p "Git name (e.g. John Chan): " GIT_NAME
read -p "Git email: " GIT_EMAIL
git config --global user.name "$GIT_NAME"
git config --global user.email "$GIT_EMAIL"

# --- SSH key + GitHub auth ---
echo "[7/7] Setting up SSH & GitHub auth..."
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

if ! gh auth status &>/dev/null; then
    gh auth login --git-protocol ssh --web
else
    echo "Already authenticated with GitHub CLI."
fi

# --- Verify ---
echo ""
echo "=============================="
echo "  Setup Complete!"
echo "=============================="
echo "  Conda:   $(conda --version)"
echo "  Python:  $(python3 --version)"
echo "  Node:    $(node -v)"
echo "  npm:     $(npm -v)"
echo "  Git:     $(git --version)"
echo "  gh:      $(gh --version | head -1)"
echo "  SSH:     $(ssh -T git@github.com 2>&1 | head -1)"
echo "=============================="
