# Azure AD SSO Setup Guide for CloudLearnApp

## Overview
This guide explains how to configure Azure AD Single Sign-On (SSO) for your CloudLearnApp .NET 10 application deployed on Azure App Service.

## Prerequisites
- Azure subscription with admin access
- Application already deployed to Azure App Service
- App URL: `https://cloudlearnapp.azurewebsites.net` (or your custom URL)

---

## Step 1: Register Application in Azure AD

### 1.1 Go to Azure AD App Registrations
1. Open [Azure Portal](https://portal.azure.com)
2. Navigate to **Azure Active Directory** → **App Registrations**
3. Click **+ New registration**

### 1.2 Register App Details
Fill in the following:
- **Name**: `CloudLearnApp` (or your preferred name)
- **Supported account types**: `Accounts in this organizational directory only`
- **Redirect URI**: 
  - Platform: `Web`
  - URI: `https://cloudlearnapp.azurewebsites.net/signin-oidc`
  - Dev URI: `https://localhost:5001/signin-oidc`

Click **Register**

### 1.3 Get Application Details
On the app's **Overview** page, note:
- **Application (client) ID** ← Save this (CLIENT_ID)
- **Directory (tenant) ID** ← Save this (TENANT_ID)

---

## Step 2: Create Client Secret

### 2.1 Create Secret
1. Go to **Certificates & secrets**
2. Click **+ New client secret**
3. Add description: `CloudLearnApp-Secret`
4. Expires: `12 months`
5. Click **Add**

### 2.2 Copy Secret
⚠️ **Important**: Copy the secret VALUE immediately (you won't see it again)
- Save this as CLIENT_SECRET

---

## Step 3: Configure API Permissions

### 3.1 Add Permissions
1. Go to **API permissions**
2. Click **+ Add a permission**
3. Select **Microsoft Graph**
4. Select **Delegated permissions**
5. Search and select:
   - `User.Read` (Read user profile)
   - `email` (Access email address)
   - `profile` (Read basic profile)
6. Click **Add permissions**

### 3.2 Grant Admin Consent
1. Click **Grant admin consent for [Directory]**
2. Click **Yes**

---

## Step 4: Configure Application in Azure App Service

### Option A: Using Azure CLI (Recommended)
```bash
# Set the Azure AD credentials
az webapp config appsettings set \
  --resource-group cloudlearn-rg \
  --name cloudlearnapp \
  --settings \
  AzureAD__Instance="https://login.microsoftonline.com/" \
  AzureAD__TenantId="YOUR_TENANT_ID" \
  AzureAD__ClientId="YOUR_CLIENT_ID" \
  AzureAD__ClientSecret="YOUR_CLIENT_SECRET"

# Restart the app
az webapp restart \
  --resource-group cloudlearn-rg \
  --name cloudlearnapp
```

Replace:
- `YOUR_TENANT_ID` - Directory (tenant) ID from Step 1.3
- `YOUR_CLIENT_ID` - Application (client) ID from Step 1.3
- `YOUR_CLIENT_SECRET` - Secret value from Step 2.2

### Option B: Using Azure Portal
1. Go to **Azure Portal** → **App Services** → **cloudlearnapp**
2. Click **Configuration** (left sidebar)
3. Click **+ New application setting** for each:
   - Name: `AzureAD__TenantId` | Value: `YOUR_TENANT_ID`
   - Name: `AzureAD__ClientId` | Value: `YOUR_CLIENT_ID`
   - Name: `AzureAD__ClientSecret` | Value: `YOUR_CLIENT_SECRET`
4. Click **Save** → Click **Continue**
5. App will restart automatically

---

## Step 5: Add Sign-Out Redirect URI

### 5.1 Update Redirect URIs
1. Go to app registration in Azure AD
2. Click **Authentication** (left sidebar)
3. Under **Redirect URIs**, click **+ Add URI**
4. Add: `https://cloudlearnapp.azurewebsites.net/signout-callback-oidc`
5. Click **Save**

---

## Step 6: Test SSO

### 6.1 Access Application
1. Open `https://cloudlearnapp.azurewebsites.net`
2. You should be redirected to Azure AD login
3. Sign in with your Azure AD user credentials
4. You'll be redirected back to the app

### 6.2 View User Information
The app displays:
```
User logged in: [user@yourdomain.onmicrosoft.com]
```

---

## Step 7: Enable Multi-Tenant Support (Optional)

If you want users from different organizations to sign in:

### 7.1 Update App Registration
1. Go to **Authentication**
2. Under **Supported account types**, select **Accounts in any organizational directory**
3. Click **Save**

### 7.2 Update appsettings.json
```json
"AzureAD": {
  "Instance": "https://login.microsoftonline.com/",
  "TenantId": "common",  // Changed from specific tenant ID
  "ClientId": "YOUR_CLIENT_ID",
  "ClientSecret": "YOUR_CLIENT_SECRET"
}
```

---

## Troubleshooting

### Issue: "Application not found in directory"
**Solution**: Check that `AzureAD__ClientId` is set correctly in App Service settings

### Issue: "Redirect URI mismatch"
**Solution**: Ensure the redirect URI in Azure AD exactly matches your app URL (including https://)

### Issue: "Invalid client secret"
**Solution**: Regenerate the secret and update immediately (secrets expire or may have changed)

### Issue: "AADSTS50058 - Silent sign-in request failed"
**Solution**: This is normal for first-time sign-in. User needs to authenticate at least once

### View Live Logs
```bash
az webapp log tail \
  --resource-group cloudlearn-rg \
  --name cloudlearnapp
```

---

## Security Best Practices

✅ **Do:**
- Store secrets in Azure Key Vault (production)
- Rotate client secrets every 12 months
- Use HTTPS only
- Enable Multi-Factor Authentication (MFA)
- Restrict API permissions to minimum required

❌ **Don't:**
- Commit secrets to git
- Share client secret
- Use same secret across environments
- Enable unnecessary permissions

---

## Additional Features

### Add Logout Button
Update `Layout.cshtml`:
```html
@if (User.Identity?.IsAuthenticated ?? false)
{
    <button class="btn btn-link">
        <a href="https://login.microsoftonline.com/common/oauth2/v2.0/logout?post_logout_redirect_uri=https://cloudlearnapp.azurewebsites.net">
            Logout
        </a>
    </button>
}
```

### Access User Information
In your controller:
```csharp
var userName = User.Identity?.Name;  // email
var userId = User.FindFirst("oid")?.Value;  // Object ID
var claims = User.Claims;  // All claims
```

---

## References
- [Microsoft Identity Web Documentation](https://github.com/AzureAD/microsoft-identity-web)
- [Azure AD Integration Guide](https://learn.microsoft.com/en-us/azure/active-directory/develop/quickstart-v2-aspnet-core-web-app)
- [App Service Authentication](https://learn.microsoft.com/en-us/azure/app-service/overview-authentication-authorization)
