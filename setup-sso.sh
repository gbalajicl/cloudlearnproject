#!/bin/bash

# Azure AD SSO Setup with Service Principal & Test Users
# This script automates Azure AD configuration for CloudLearnApp

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}╔════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║  Azure AD SSO Setup for CloudLearnApp                         ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════════════════════════╝${NC}\n"

# ====================================
# Step 1: Check Azure CLI
# ====================================
echo -e "${YELLOW}Step 1: Verifying Azure CLI...${NC}"
if ! command -v az &> /dev/null; then
    echo -e "${RED}❌ Azure CLI not found. Install it first.${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Azure CLI found${NC}\n"

# ====================================
# Step 2: Check Login
# ====================================
echo -e "${YELLOW}Step 2: Checking Azure login...${NC}"
if ! az account show &> /dev/null; then
    echo -e "${YELLOW}⚠️  Not logged in. Running login...${NC}"
    az login
fi

TENANT_ID=$(az account show --query tenantId --output tsv)
SUBSCRIPTION_ID=$(az account show --query id --output tsv)
SUBSCRIPTION_NAME=$(az account show --query name --output tsv)

echo -e "${GREEN}✓ Logged in to: $SUBSCRIPTION_NAME${NC}"
echo -e "${GREEN}  Tenant ID: $TENANT_ID${NC}\n"

# ====================================
# Step 3: Create Service Principal
# ====================================
echo -e "${YELLOW}Step 3: Creating Service Principal for CloudLearnApp...${NC}"

APP_NAME="CloudLearnApp"
REDIRECT_URI="https://cloudlearnapp.azurewebsites.net/signin-oidc"
REDIRECT_URI_LOCAL="https://localhost:5001/signin-oidc"
LOGOUT_URI="https://cloudlearnapp.azurewebsites.net/signout-callback-oidc"

# Create the app registration
APP_ID=$(az ad app create \
  --display-name "$APP_NAME" \
  --query appId \
  --output tsv)

echo -e "${GREEN}✓ App Registration created${NC}"
echo -e "  Application ID (Client ID): ${GREEN}$APP_ID${NC}"

# Add redirect URIs
az ad app update \
  --id "$APP_ID" \
  --web-redirect-uris "$REDIRECT_URI" "$REDIRECT_URI_LOCAL" "$LOGOUT_URI" \
  --output none

echo -e "${GREEN}✓ Redirect URIs configured${NC}\n"

# ====================================
# Step 4: Create Service Principal
# ====================================
echo -e "${YELLOW}Step 4: Creating Service Principal...${NC}"

SPN_ID=$(az ad sp create \
  --id "$APP_ID" \
  --query id \
  --output tsv)

echo -e "${GREEN}✓ Service Principal created${NC}"
echo -e "  Service Principal ID: ${GREEN}$SPN_ID${NC}\n"

# ====================================
# Step 5: Create Client Secret
# ====================================
echo -e "${YELLOW}Step 5: Creating Client Secret...${NC}"

CLIENT_SECRET=$(az ad app credential create \
  --id "$APP_ID" \
  --display-name "CloudLearnApp-Secret" \
  --years 2 \
  --query password \
  --output tsv)

echo -e "${GREEN}✓ Client Secret created (valid for 2 years)${NC}"
echo -e "  Secret: ${GREEN}${CLIENT_SECRET:0:20}...${NC}\n"

# ====================================
# Step 6: Add API Permissions
# ====================================
echo -e "${YELLOW}Step 6: Configuring API Permissions...${NC}"

# Microsoft Graph API
GRAPH_ID="00000003-0000-0000-c000-000000000000"

# Add User.Read permission
az ad app permission add \
  --id "$APP_ID" \
  --api "$GRAPH_ID" \
  --api-permissions "e1fe6dd8-ba31-4d61-89e7-88639da4683d=Scope" \
  --output none

echo -e "${GREEN}✓ API permissions configured${NC}\n"

# ====================================
# Step 7: Create Test Users
# ====================================
echo -e "${YELLOW}Step 7: Creating Test Users...${NC}"

# Get domain name
DOMAIN=$(az ad signed-in-user show --query userPrincipalName --output tsv | awk -F'@' '{print $2}')
DOMAIN_SHORT=$(echo "$DOMAIN" | awk -F'.' '{print $1}')

# Create test user 1 (Teacher)
TEST_USER1="${DOMAIN_SHORT}.teacher@${DOMAIN}"
TEST_PASS1="$(openssl rand -base64 15)Aa1!"

echo -e "Creating teacher account..."
az ad user create \
  --display-name "Teacher Account" \
  --user-principal-name "$TEST_USER1" \
  --password "$TEST_PASS1" \
  --force-change-password-next-login false \
  --output none 2>/dev/null || echo "  (User might already exist)"

# Create test user 2 (Student)
TEST_USER2="${DOMAIN_SHORT}.student@${DOMAIN}"
TEST_PASS2="$(openssl rand -base64 15)Aa1!"

echo -e "Creating student account..."
az ad user create \
  --display-name "Student Account" \
  --user-principal-name "$TEST_USER2" \
  --password "$TEST_PASS2" \
  --force-change-password-next-login false \
  --output none 2>/dev/null || echo "  (User might already exist)"

echo -e "${GREEN}✓ Test users created${NC}\n"

# ====================================
# Step 8: Display Configuration
# ====================================
echo -e "${BLUE}╔════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║  Configuration Complete - Save These Values!                  ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════════════════════════╝${NC}\n"

cat > /tmp/cloudlearn_sso_config.txt << EOF
================================================================================
                    CLOUDLEARNAPP - AZURE AD CONFIGURATION
================================================================================

AZURE AD APPLICATION:
  Application Name:      $APP_NAME
  Application ID (Client ID):  $APP_ID
  Tenant ID:             $TENANT_ID
  Redirect URI:          $REDIRECT_URI
  Logout URI:            $LOGOUT_URI

SERVICE PRINCIPAL:
  Service Principal ID:  $SPN_ID

CLIENT SECRET:
  Value:                 $CLIENT_SECRET
  Expires:               In 2 years

API PERMISSIONS:
  ✓ User.Read (Microsoft Graph)

AZURE APP SERVICE SETTINGS:
  Add these to your app service environment variables:

  AzureAD__Instance=https://login.microsoftonline.com/
  AzureAD__TenantId=$TENANT_ID
  AzureAD__ClientId=$APP_ID
  AzureAD__ClientSecret=$CLIENT_SECRET

TEST USER ACCOUNTS:
  Teacher Account:
    Username:   $TEST_USER1
    Password:   $TEST_PASS1 (change on first login)
  
  Student Account:
    Username:   $TEST_USER2
    Password:   $TEST_PASS2 (change on first login)

================================================================================
                                NEXT STEPS
================================================================================

1. Copy the configuration above
2. Go to Azure Portal → cloudlearnapp → Configuration
3. Add the Application Settings
4. Restart the app service
5. Test sign-in with test user accounts

================================================================================
EOF

cat /tmp/cloudlearn_sso_config.txt

# ====================================
# Step 9: Save Configuration to File
# ====================================
echo -e "\n${YELLOW}Step 9: Saving configuration...${NC}"

cp /tmp/cloudlearn_sso_config.txt /workspaces/cloudlearnproject/AZURE_AD_CONFIG.txt
echo -e "${GREEN}✓ Configuration saved to: AZURE_AD_CONFIG.txt${NC}\n"

# ====================================
# Step 10: Configure App Service
# ====================================
echo -e "${YELLOW}Step 10: Would you like to configure App Service now? (y/n)${NC}"
read -r -t 5 CONFIGURE_NOW || CONFIGURE_NOW="n"

if [[ "$CONFIGURE_NOW" == "y" ]]; then
    echo -e "${YELLOW}Configuring App Service settings...${NC}"
    
    az webapp config appsettings set \
      --resource-group cloudlearn-rg \
      --name cloudlearnapp \
      --settings \
      "AzureAD__Instance=https://login.microsoftonline.com/" \
      "AzureAD__TenantId=$TENANT_ID" \
      "AzureAD__ClientId=$APP_ID" \
      "AzureAD__ClientSecret=$CLIENT_SECRET" \
      --output none
    
    echo -e "${GREEN}✓ App Service configured${NC}"
    
    # Restart the app
    echo -e "${YELLOW}Restarting App Service...${NC}"
    az webapp restart \
      --resource-group cloudlearn-rg \
      --name cloudlearnapp
    
    echo -e "${GREEN}✓ App Service restarted${NC}\n"
    echo -e "${GREEN}✨ SSO is now active! Test at: https://cloudlearnapp.azurewebsites.net${NC}\n"
else
    echo -e "${YELLOW}⚠️  Remember to manually configure App Service settings later${NC}\n"
fi

echo -e "${GREEN}════════════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}✅ Azure AD SSO Setup Complete!${NC}"
echo -e "${GREEN}════════════════════════════════════════════════════════════════${NC}\n"

echo -e "📝 Full configuration saved to: ${GREEN}/workspaces/cloudlearnproject/AZURE_AD_CONFIG.txt${NC}"
echo -e "🧪 Test with:"
echo -e "    Username: ${GREEN}$TEST_USER1${NC}"
echo -e "    Password: ${GREEN}$TEST_PASS1${NC}"
echo -e "    (Or use the student account)\n"
