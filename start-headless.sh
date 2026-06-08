#!/bin/bash
cd /home/oleh/FreeQwenApi
export CHROME_HEADLESS=true
export SKIP_ACCOUNT_MENU=true
export PORT=3264
export HOST=0.0.0.0

# Check if tokens exist
if [ ! -f session/tokens.json ]; then
    echo "❌ No tokens.json found!"
    echo "   Run auth on MacBook first, then copy session/tokens.json here."
    exit 1
fi

echo "🚀 Starting FreeQwenApi in headless mode..."
echo "   API: http://0.0.0.0:3264/api"
echo ""

nohup node index.js > /tmp/freeqwen.log 2>&1 < /dev/null &
echo $! > /tmp/freeqwen.pid
echo "✅ Server started (PID: $(cat /tmp/freeqwen.pid))"
echo "   Logs: tail -f /tmp/freeqwen.log"
