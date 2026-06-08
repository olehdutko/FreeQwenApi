#!/bin/bash
# ============================================================
# FreeQwenApi Token Extractor for MacBook → Linux Server
# ============================================================
# Usage:
#   1. On MacBook: ./extract-token-macos.sh
#   2. Copy output to server ~/FreeQwenApi/session/
#   3. On server: node index-headless.js
# ============================================================

set -e

echo "====================================="
echo "  FreeQwenApi Token Extractor"
echo "====================================="

# Check if running on macOS
if [[ "$OSTYPE" != "darwin"* ]]; then
    echo "⚠️  This script is for macOS only."
    echo "For Linux, run 'npm run auth' directly if you have a browser."
    exit 1
fi

# Check if FreeQwenApi directory exists
if [ ! -d "FreeQwenApi" ]; then
    echo "❌ FreeQwenApi directory not found."
    echo "Please clone it first:"
    echo "  git clone https://github.com/y13sint/FreeQwenApi.git"
    exit 1
fi

cd FreeQwenApi

# Check if dependencies are installed
if [ ! -d "node_modules" ]; then
    echo "📦 Installing dependencies..."
    npm install
fi

# Create session directory
mkdir -p session/accounts/default

echo ""
echo "🔐 Step 1: Opening Chrome for Qwen Chat authentication..."
echo "   → Log in to Qwen Chat (https://chat.qwen.ai)"
echo "   → The token will be automatically extracted"
echo ""

# Run the auth script
npm run auth

echo ""
echo "✅ Authentication complete!"
echo ""

# Show token info
if [ -f "session/tokens.json" ]; then
    echo "📄 Tokens file created:"
    cat session/tokens.json
    echo ""
fi

if [ -f "session/accounts/default/cookies.json" ]; then
    echo "🍪 Cookies saved"
fi

# Create a tarball for easy transfer
echo ""
echo "📦 Creating transfer package..."
tar -czf /tmp/freeqwen-session.tar.gz session/
echo "   → Package: /tmp/freeqwen-session.tar.gz"

echo ""
echo "====================================="
echo "  Transfer to Linux Server:"
echo "====================================="
echo ""
echo "Option 1 — SCP (if you have SSH access):"
echo "  scp /tmp/freeqwen-session.tar.gz user@your-server:/tmp/"
echo "  ssh user@your-server 'cd ~/FreeQwenApi && tar -xzf /tmp/freeqwen-session.tar.gz'"
echo ""
echo "Option 2 — Copy the JSON manually:"
echo "  cat session/tokens.json"
echo "  # Copy the JSON output and paste on the server"
echo ""
echo "Option 3 — Use Telegram to send the file"
echo ""
echo "After transfer, start the server:"
echo "  export CHROME_HEADLESS=true"
echo "  node index-headless.js"
echo ""
echo "🎉 Done!"
