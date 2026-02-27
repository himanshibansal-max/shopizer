#!/bin/bash

# Shopizer Artifact Downloader and Runner
# Usage: ./deploy-local.sh <github-token> <run-id>

set -e

GITHUB_TOKEN=${1:-$GITHUB_TOKEN}
RUN_ID=${2}
REPO_OWNER="YOUR_GITHUB_USERNAME"
REPO_NAME="shopizer"
ARTIFACT_NAME="shopizer-app"
DOWNLOAD_DIR="./artifacts"
APP_DIR="./shopizer-app"

if [ -z "$GITHUB_TOKEN" ]; then
    echo "Error: GitHub token required"
    echo "Usage: ./deploy-local.sh <github-token> [run-id]"
    exit 1
fi

# Get latest successful run if RUN_ID not provided
if [ -z "$RUN_ID" ]; then
    echo "Fetching latest successful workflow run..."
    RUN_ID=$(curl -s -H "Authorization: token $GITHUB_TOKEN" \
        "https://api.github.com/repos/$REPO_OWNER/$REPO_NAME/actions/runs?status=success&per_page=1" \
        | grep -o '"id": [0-9]*' | head -1 | cut -d' ' -f2)
    
    if [ -z "$RUN_ID" ]; then
        echo "Error: No successful runs found"
        exit 1
    fi
    echo "Using run ID: $RUN_ID"
fi

# Get artifact download URL
echo "Fetching artifact URL..."
ARTIFACT_URL=$(curl -s -H "Authorization: token $GITHUB_TOKEN" \
    "https://api.github.com/repos/$REPO_OWNER/$REPO_NAME/actions/runs/$RUN_ID/artifacts" \
    | grep -A 3 "\"name\": \"$ARTIFACT_NAME\"" | grep "archive_download_url" | cut -d'"' -f4)

if [ -z "$ARTIFACT_URL" ]; then
    echo "Error: Artifact not found"
    exit 1
fi

# Download artifact
echo "Downloading artifact..."
mkdir -p $DOWNLOAD_DIR
curl -L -H "Authorization: token $GITHUB_TOKEN" \
    -o "$DOWNLOAD_DIR/shopizer-app.zip" \
    "$ARTIFACT_URL"

# Extract artifact
echo "Extracting artifact..."
mkdir -p $APP_DIR
unzip -o "$DOWNLOAD_DIR/shopizer-app.zip" -d $APP_DIR

# Check MySQL
echo "Checking MySQL connection..."
if ! mysql -u shopizer -pshopizer123 -e "USE SALESMANAGER;" 2>/dev/null; then
    echo "Error: MySQL not accessible. Please ensure MySQL is running with SALESMANAGER database."
    exit 1
fi

# Stop existing instance
echo "Stopping existing Shopizer instance..."
pkill -f "shopizer.jar" || true
sleep 2

# Run application
echo "Starting Shopizer..."
cd $APP_DIR
nohup java -jar shopizer.jar > shopizer.log 2>&1 &
APP_PID=$!

echo "Shopizer started with PID: $APP_PID"
echo "Waiting for application to start..."
sleep 15

# Health check
if curl -s http://localhost:8080/actuator/health | grep -q "UP"; then
    echo "✅ Shopizer is running successfully!"
    echo "   API: http://localhost:8080/swagger-ui.html"
    echo "   Logs: tail -f $APP_DIR/shopizer.log"
else
    echo "❌ Shopizer failed to start. Check logs: $APP_DIR/shopizer.log"
    exit 1
fi
