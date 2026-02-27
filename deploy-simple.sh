#!/bin/bash

# Simple Local Deployment Script (without GitHub API)
# Downloads artifact from GitHub Actions UI manually

set -e

ARTIFACT_ZIP=${1:-"shopizer-app.zip"}
APP_DIR="./shopizer-app"

if [ ! -f "$ARTIFACT_ZIP" ]; then
    echo "Error: Artifact file not found: $ARTIFACT_ZIP"
    echo ""
    echo "To download artifact:"
    echo "1. Go to: https://github.com/YOUR_USERNAME/shopizer/actions"
    echo "2. Click on latest successful workflow run"
    echo "3. Download 'shopizer-app' artifact"
    echo "4. Run: ./deploy-simple.sh shopizer-app.zip"
    exit 1
fi

echo "Extracting artifact..."
rm -rf $APP_DIR
mkdir -p $APP_DIR
unzip -o "$ARTIFACT_ZIP" -d $APP_DIR

echo "Checking MySQL..."
if ! mysql -u shopizer -pshopizer123 -e "USE SALESMANAGER;" 2>/dev/null; then
    echo "Error: MySQL not accessible"
    exit 1
fi

echo "Stopping existing instance..."
pkill -f "shopizer.jar" || true
sleep 2

echo "Starting Shopizer..."
cd $APP_DIR
nohup java -jar shopizer.jar > shopizer.log 2>&1 &
echo $! > shopizer.pid

echo "Waiting for startup..."
sleep 15

if curl -s http://localhost:8080/actuator/health | grep -q "UP"; then
    echo "✅ Shopizer running at http://localhost:8080"
    echo "   PID: $(cat shopizer.pid)"
    echo "   Logs: tail -f $APP_DIR/shopizer.log"
else
    echo "❌ Failed to start. Check: $APP_DIR/shopizer.log"
    exit 1
fi
