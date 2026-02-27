#!/bin/bash

# Test CI/CD Setup

echo "🔍 Checking CI/CD Setup..."
echo ""

# Check files
echo "✓ Checking files..."
files=(".github/workflows/ci.yml" "deploy-local.sh" "deploy-simple.sh" "stop-shopizer.sh" "CI-CD-README.md")
for file in "${files[@]}"; do
    if [ -f "$file" ]; then
        echo "  ✅ $file"
    else
        echo "  ❌ $file missing"
    fi
done

echo ""
echo "✓ Checking executables..."
scripts=("deploy-local.sh" "deploy-simple.sh" "stop-shopizer.sh")
for script in "${scripts[@]}"; do
    if [ -x "$script" ]; then
        echo "  ✅ $script is executable"
    else
        echo "  ❌ $script not executable"
    fi
done

echo ""
echo "✓ Checking Java..."
if java -version 2>&1 | grep -q "17"; then
    echo "  ✅ Java 17 installed"
else
    echo "  ⚠️  Java 17 not found"
fi

echo ""
echo "✓ Checking MySQL..."
if mysql -u shopizer -pshopizer123 -e "USE SALESMANAGER;" 2>/dev/null; then
    echo "  ✅ MySQL accessible"
else
    echo "  ⚠️  MySQL not accessible"
fi

echo ""
echo "✓ Checking Maven..."
if command -v mvn &> /dev/null; then
    echo "  ✅ Maven installed"
else
    echo "  ⚠️  Maven not found"
fi

echo ""
echo "📋 Next Steps:"
echo "1. Update REPO_OWNER in deploy-local.sh"
echo "2. Commit and push to GitHub:"
echo "   git add .github/ *.sh *.md"
echo "   git commit -m 'Add CI/CD pipeline'"
echo "   git push origin main"
echo "3. Check GitHub Actions tab for build status"
echo "4. Download artifact and run: ./deploy-simple.sh shopizer-app.zip"
