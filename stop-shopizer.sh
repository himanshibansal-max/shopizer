#!/bin/bash

# Stop Shopizer Application

if [ -f "shopizer-app/shopizer.pid" ]; then
    PID=$(cat shopizer-app/shopizer.pid)
    echo "Stopping Shopizer (PID: $PID)..."
    kill $PID 2>/dev/null || true
    rm shopizer-app/shopizer.pid
    echo "✅ Shopizer stopped"
else
    echo "Stopping all Shopizer instances..."
    pkill -f "shopizer.jar" || echo "No running instances found"
fi
