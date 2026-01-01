#!/bin/bash

echo "=== GitHub SSH Setup for WSL Ubuntu (Marsel) ==="

# -------- CONFIG (ALREADY SET FOR YOU) --------
GIT_NAME="Marsel"
GIT_EMAIL="brikmarsel@gmail.com"
BASE_DIR="$HOME/07_GIT"
REPO_DIR="$BASE_DIR/REPO_01"
SSH_KEY="$HOME/.ssh/id_ed25519"
# ---------------------------------------------

echo "[1/9] Updating system & installing git..."
sudo apt update && sudo apt install git -y

echo "[2/9] Configuring git user..."
git config --global user.name "$GIT_NAME"
git config --global user.email "$GIT_EMAIL"

echo "[3/9] Creating project folders..."
mkdir -p "$REPO_DIR"

echo "[4/9] Preparing SSH directory..."
mkdir -p ~/.ssh
chmod 700 ~/.ssh

if [ ! -f "$SSH_KEY" ]; then
  echo "[5/9] Generating SSH key..."
  ssh-keygen -t ed25519 -f "$SSH_KEY" -C "$GIT_EMAIL" -N ""
else
  echo "[5/9] SSH key already exists, skipping generation"
fi

echo "[6/9] Starting ssh-agent..."
eval "$(ssh-agent -s)"

echo "[7/9] Adding SSH key to agent..."
ssh-add "$SSH_KEY"

echo "[8/9] Making SSH agent persistent..."
grep -q "SSH Agent auto-start (WSL)" ~/.bashrc || cat <<'EOF' >> ~/.bashrc

# --- SSH Agent auto-start (WSL) ---
if ! pgrep -u "$USER" ssh-agent >/dev/null; then
  eval "$(ssh-agent -s)" >/dev/null
fi
ssh-add -l >/dev/null 2>&1 || ssh-add ~/.ssh/id_ed25519 >/dev/null 2>&1
EOF

echo "[9/9] Initializing git repo..."
cd "$REPO_DIR"
git init

echo ""
echo "======================================"
echo "SETUP COMPLETE ✅"
echo ""
echo "👉 COPY THIS KEY TO GITHUB:"
echo "https://github.com/settings/keys"
echo ""
cat ~/.ssh/id_ed25519.pub
echo ""
echo "Then test with:"
echo "ssh -T git@github.com"
echo "======================================"

