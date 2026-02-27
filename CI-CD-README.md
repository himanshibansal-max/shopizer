# Shopizer CI/CD Setup

## GitHub Actions CI Pipeline

The CI pipeline automatically:
- ✅ Builds the project with Maven
- ✅ Runs all tests
- ✅ Creates deployable JAR artifact
- ✅ Uploads artifact for 30 days

### Triggers
- Push to `main`, `master`, or `develop` branches
- Pull requests to these branches

### Artifacts
- **shopizer-app**: Deployable JAR file
- **test-reports**: Test results and reports

## Local Deployment

### Option 1: Automated Download (requires GitHub token)

```bash
# Set your GitHub token
export GITHUB_TOKEN="your_github_token"

# Download and deploy latest artifact
./deploy-local.sh

# Or specify a specific run ID
./deploy-local.sh your_token 1234567890
```

### Option 2: Manual Download (simpler)

1. Go to GitHub Actions: `https://github.com/YOUR_USERNAME/shopizer/actions`
2. Click on latest successful workflow run
3. Download `shopizer-app` artifact
4. Run deployment:

```bash
./deploy-simple.sh shopizer-app.zip
```

## Prerequisites

- Java 17 installed
- MySQL running with SALESMANAGER database
- MySQL user: `shopizer` / password: `shopizer123`

## Setup Instructions

### 1. Update Repository Info

Edit `deploy-local.sh` and update:
```bash
REPO_OWNER="YOUR_GITHUB_USERNAME"
REPO_NAME="shopizer"
```

### 2. Create GitHub Token

1. Go to GitHub Settings → Developer settings → Personal access tokens
2. Generate new token with `repo` and `actions:read` scopes
3. Save the token securely

### 3. Push to GitHub

```bash
git add .github/workflows/ci.yml deploy-local.sh deploy-simple.sh
git commit -m "Add CI/CD pipeline"
git push origin main
```

### 4. Monitor Build

- Go to Actions tab in your GitHub repository
- Watch the workflow run
- Download artifacts once build succeeds

## Application Management

### Start Application
```bash
./deploy-simple.sh shopizer-app.zip
```

### Stop Application
```bash
pkill -f shopizer.jar
```

### View Logs
```bash
tail -f shopizer-app/shopizer.log
```

### Check Status
```bash
curl http://localhost:8080/actuator/health
```

## Endpoints

- API Documentation: http://localhost:8080/swagger-ui.html
- Health Check: http://localhost:8080/actuator/health
- Products API: http://localhost:8080/api/v1/products?lang=en&store=DEFAULT
