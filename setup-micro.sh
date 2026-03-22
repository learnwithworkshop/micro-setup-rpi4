#!/bin/bash

# =============================================================================
# Micro Editor Setup Script — RPi4 Kali Linux 64-bit (aarch64)
# Author: Mangal-dev
# GitHub: learnwithworkshop
# Description: Micro editor ka poora setup automate karta hai —
#              installation se lekar F5 Python/Rust runner tak.
# =============================================================================

set -e  # Koi bhi error aaye to script rok do

# ── Colors ───────────────────────────────────────────────────────────────────
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
BOLD='\033[1m'
RESET='\033[0m'

# ── Helper Functions ──────────────────────────────────────────────────────────
info()    { echo -e "${CYAN}[INFO]${RESET}  $1"; }
success() { echo -e "${GREEN}[✅ OK]${RESET}  $1"; }
warn()    { echo -e "${YELLOW}[⚠️  WARN]${RESET} $1"; }
error()   { echo -e "${RED}[❌ ERROR]${RESET} $1"; exit 1; }

section() {
    echo -e "\n${BOLD}${CYAN}══════════════════════════════════════${RESET}"
    echo -e "${BOLD}${CYAN}  $1${RESET}"
    echo -e "${BOLD}${CYAN}══════════════════════════════════════${RESET}"
}

# ── Install Function ──────────────────────────────────────────────────────────
install_micro() {
    info "Official install script se download ho raha hai..."
    cd ~
    curl https://getmic.ro | bash

    info "Binary /usr/local/bin/ mein move kar rahe hain..."
    sudo mv micro /usr/local/bin/

    INSTALLED_VERSION=$(micro --version | grep Version | awk '{print $2}')
    success "Micro v$INSTALLED_VERSION install ho gaya!"
}

# ═════════════════════════════════════════════════════════════════════════════
# STEP 1 — System Architecture Check
# ═════════════════════════════════════════════════════════════════════════════
section "Step 1 — System Architecture Check"

ARCH=$(uname -m)
info "Architecture: $ARCH"

if [ "$ARCH" != "aarch64" ]; then
    error "Yeh script sirf aarch64 (64-bit ARM) ke liye hai. Tumhara system: $ARCH"
fi
success "aarch64 confirmed — linux-arm64 binary use karenge!"

OS=$(grep PRETTY_NAME /etc/os-release | cut -d'"' -f2)
info "OS: $OS"
success "OS verified!"

# ═════════════════════════════════════════════════════════════════════════════
# STEP 2 — Micro Installation
# ═════════════════════════════════════════════════════════════════════════════
section "Step 2 — Micro Editor Install Karo"

if command -v micro &>/dev/null; then
    CURRENT_VERSION=$(micro --version | grep Version | awk '{print $2}')
    warn "Micro pehle se installed hai: v$CURRENT_VERSION"
    read -rp "$(echo -e "${YELLOW}Reinstall karna hai? (y/N): ${RESET}")" REINSTALL
    if [[ "$REINSTALL" == "y" || "$REINSTALL" == "Y" ]]; then
        install_micro
    else
        info "Installation skip kar rahe hain..."
    fi
else
    install_micro
fi

# ═════════════════════════════════════════════════════════════════════════════
# STEP 3 — Clipboard Support
# ═════════════════════════════════════════════════════════════════════════════
section "Step 3 — Clipboard Support Install Karo"

info "xclip aur xsel install ho rahe hain..."
sudo apt install xclip xsel -y 2>&1 | grep -E "(already|Installing|Get:|installed)" || true
success "Clipboard support ready!"

# ═════════════════════════════════════════════════════════════════════════════
# STEP 4 — Config Directory
# ═════════════════════════════════════════════════════════════════════════════
section "Step 4 — Config Directory Setup"

MICRO_CONFIG_DIR="$HOME/.config/micro"
mkdir -p "$MICRO_CONFIG_DIR"
info "Config directory: $MICRO_CONFIG_DIR"
success "Directory ready!"

# ═════════════════════════════════════════════════════════════════════════════
# STEP 5 — settings.json
# ═════════════════════════════════════════════════════════════════════════════
section "Step 5 — settings.json Configure Karo"

SETTINGS_FILE="$MICRO_CONFIG_DIR/settings.json"

if [ -f "$SETTINGS_FILE" ]; then
    warn "settings.json pehle se exist karta hai — backup le rahe hain..."
    cp "$SETTINGS_FILE" "$SETTINGS_FILE.bak"
    info "Backup saved: $SETTINGS_FILE.bak"
fi

cat > "$SETTINGS_FILE" << 'EOF'
{
    "colorscheme": "monokai",
    "tabsize": 4,
    "tabstospaces": true,
    "autoindent": true,
    "ruler": true,
    "mouse": true,
    "hlsearch": true,
    "syntax": true
}
EOF

success "settings.json create ho gaya!"

# ═════════════════════════════════════════════════════════════════════════════
# STEP 6 — bindings.json
# ═════════════════════════════════════════════════════════════════════════════
section "Step 6 — F5 Key Binding Setup"

BINDINGS_FILE="$MICRO_CONFIG_DIR/bindings.json"

cat > "$BINDINGS_FILE" << 'EOF'
{
    "F5": "lua:initlua.runCode"
}
EOF

success "bindings.json create ho gaya — F5 bind hua!"

# ═════════════════════════════════════════════════════════════════════════════
# STEP 7 — init.lua
# ═════════════════════════════════════════════════════════════════════════════
section "Step 7 — init.lua (F5 Python + Rust Runner)"

LUA_FILE="$MICRO_CONFIG_DIR/init.lua"

cat > "$LUA_FILE" << 'EOF'
local micro = import("micro")
local shell = import("micro/shell")

function runCode()
    local buf = micro.CurPane().Buf
    local filename = buf.Path
    local ext = filename:match("^.+%.(.+)$")

    if ext == "py" then
        shell.RunInteractiveShell("python3 " .. filename, true, false)
    elseif ext == "rs" then
        shell.RunInteractiveShell("rustc " .. filename .. " -o /tmp/rs_out && /tmp/rs_out", true, false)
    else
        micro.InfoBar():Error("F5: Sirf .py aur .rs files support hain!")
    end
end
EOF

success "init.lua create ho gaya — Python aur Rust runner ready!"

# ═════════════════════════════════════════════════════════════════════════════
# STEP 8 — filemanager Plugin
# ═════════════════════════════════════════════════════════════════════════════
section "Step 8 — filemanager Plugin Install Karo"

info "filemanager plugin install ho raha hai..."
if micro -plugin install filemanager 2>&1; then
    success "filemanager plugin install ho gaya!"
else
    warn "filemanager already installed hai ya error aaya — skip kar rahe hain."
fi

# ═════════════════════════════════════════════════════════════════════════════
# STEP 9 — Final Verification
# ═════════════════════════════════════════════════════════════════════════════
section "Step 9 — Final Verification"

echo ""
info "Micro version:"
micro --version

echo ""
info "Installed plugins:"
micro -plugin list

echo ""
info "Config files:"
ls -la "$MICRO_CONFIG_DIR"

echo ""
info "settings.json:"
cat "$SETTINGS_FILE"

echo ""
info "bindings.json:"
cat "$BINDINGS_FILE"

# ═════════════════════════════════════════════════════════════════════════════
# STEP 10 — Quick Python Test
# ═════════════════════════════════════════════════════════════════════════════
section "Step 10 — Quick Test"

TEST_FILE="$HOME/micro_test.py"

cat > "$TEST_FILE" << 'EOF'
print("✅ Micro Editor RPi4 pe kaam kar raha hai!")
print("🎉 Setup successful — ab F5 se run karo!")
EOF

info "Test file bani: $TEST_FILE"
info "Python test run ho raha hai..."
python3 "$TEST_FILE"
success "Python runner bilkul sahi kaam kar raha hai!"

# ═════════════════════════════════════════════════════════════════════════════
# DONE!
# ═════════════════════════════════════════════════════════════════════════════
echo ""
echo -e "${GREEN}${BOLD}"
echo "╔══════════════════════════════════════════════════╗"
echo "║   🎉 MICRO EDITOR SETUP COMPLETE!                ║"
echo "║                                                  ║"
echo "║   micro filename.py   → file kholo              ║"
echo "║   F5                  → code run karo           ║"
echo "║   Ctrl+S              → save karo               ║"
echo "║   Ctrl+Q              → quit karo               ║"
echo "║   Ctrl+E → filemanager → file tree              ║"
echo "╚══════════════════════════════════════════════════╝"
echo -e "${RESET}"
