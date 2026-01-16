# Deployment Guide - CloudLearnApp to Azure App Service

## Prerequisites
- Azure subscription
- Azure CLI installed (✓ Already done)
- .NET SDK (✓ Already installed - 10.0.100)
- Git (✓ Already configured)

## Step 1: Create Azure Resource Group
```bash
az group create --name cloudlearn-rg --location eastus
```

## Step 2: Create Azure App Service Plan
```bash
az appservice plan create \
  --name cloudlearn-plan \
  --resource-group cloudlearn-rg \
  --sku B2 \
  --is-linux
```

## Step 3: Create Azure Web App
```bash
az webapp create \
  --resource-group cloudlearn-rg \
  --plan cloudlearn-plan \
  --name cloudlearnapp \
  --runtime "DOTNETCORE|10.0" \
  --runtime-version "10.0.0"
```

## Step 4: Deploy Using ZIP Deployment

### Option A: Manual Deployment (Recommended for first time)
```bash
# Build and publish the application
dotnet publish -c Release -o ./publish

# Create a zip file
cd publish
zip -r ../cloudlearnapp.zip .

# Deploy to Azure App Service
az webapp deployment source config-zip \
  --resource-group cloudlearn-rg \
  --name cloudlearnapp \
  --src ../cloudlearnapp.zip
```

### Option B: Deploy Using Git (CI/CD)
```bash
# Create deployment user
az webapp deployment user set \
  --user-name <username> \
  --password <password>

# Set deployment source
az webapp deployment source config-local-git \
  --name cloudlearnapp \
  --resource-group cloudlearn-rg

# Add Azure remote to git
git remote add azure <git-url-from-above>

# Push to deploy
git push azure main
```

### Option C: GitHub Actions (Automated)
1. Go to your Azure App Service in the Azure Portal
2. Click "Deployment Center"
3. Select "GitHub"
4. Authorize and select your repository
5. The publish profile will be automatically added as a secret
6. The workflow file (.github/workflows/deploy-to-azure.yml) will handle automated deployments

## Step 5: Configure App Settings
```bash
# Set environment variables on Azure
az webapp config appsettings set \
  --resource-group cloudlearn-rg \
  --name cloudlearnapp \
  --settings \
  WEBSITES_ENABLE_APP_SERVICE_STORAGE=false \
  SCM_DO_BUILD_DURING_DEPLOYMENT=true
```

## Step 6: Check Deployment Status
```bash
# Get deployment logs
az webapp log tail \
  --name cloudlearnapp \
  --resource-group cloudlearn-rg

# Check app status
az webapp show \
  --resource-group cloudlearn-rg \
  --name cloudlearnapp \
  --query "defaultHostName"
```

## Step 7: Access Your Application
Visit: `https://cloudlearnapp.azurewebsites.net`

## Troubleshooting

### View Live Logs
```bash
az webapp log tail --name cloudlearnapp --resource-group cloudlearn-rg
```

### Check Application Settings
```bash
az webapp config show --resource-group cloudlearn-rg --name cloudlearnapp
```

### Restart the App
```bash
az webapp restart --resource-group cloudlearn-rg --name cloudlearnapp
```

### Enable SSH for Debugging
```bash
az webapp create-remote-connection --resource-group cloudlearn-rg --name cloudlearnapp
```

## Local Testing Before Deployment

### Run locally to test
```bash
dotnet run
```

### Test with Release configuration
```bash
dotnet publish -c Release -o ./publish
cd publish
dotnet CloudLearnApp.dll
```

## Next Steps
1. Update `CloudLearnApp.csproj` with your app's assembly name if needed
2. Configure Azure AD authentication in appsettings.json if using auth
3. Set up custom domain if needed
4. Configure SSL certificate
5. Set up monitoring and alerts in Azure Portal
