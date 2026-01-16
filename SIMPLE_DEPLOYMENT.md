# CloudLearnApp - Complete Deployment Guide (Simplified)

## The Problem You Had
You copied markdown links instead of plain text commands. **This is fixed now** - just copy the plain commands below.

---

## 🚀 Deployment in 4 Simple Steps

### Step 1: Deploy Application to Azure (10 minutes)
```bash
cd /workspaces/cloudlearnproject
chmod +x deploy.sh
./deploy.sh
```

**What happens:**
- Creates Azure Resource Group
- Creates App Service Plan
- Creates Web App
- Deploys your .NET 10 app
- Displays your app URL

**After this completes, note your app URL** (looks like: `https://cloudlearnapp.azurewebsites.net`)

---

### Step 2: Set Up Azure AD SSO (10 minutes)
```bash
chmod +x setup-sso.sh
./setup-sso.sh
```

**What happens:**
- Creates App Registration in Azure AD
- Creates Service Principal
- Generates Client Secret
- Creates test user accounts (Teacher & Student)
- Shows you all credentials
- Optionally configures App Service automatically

---

### Step 3: Test Your App (5 minutes)

**Open your app URL:**
```
https://cloudlearnapp.azurewebsites.net
```

**You should see:**
- ✅ Azure AD login screen
- ✅ Redirect to Microsoft login
- ✅ Login with test credentials
- ✅ See "User logged in: [your-email]"
- ✅ Access to Dashboard

---

### Step 4: Done! Your App is Live 🎉

Your learning platform is now:
- ✅ Hosted in Azure App Service
- ✅ Secured with Azure AD SSO
- ✅ Ready for real users

---

## 🔐 Test User Accounts

After running `setup-sso.sh`, you'll get:

**Teacher Account:**
- Email: `[domain].teacher@[yourdomain].onmicrosoft.com`
- Password: [Displayed in setup output]

**Student Account:**
- Email: `[domain].student@[yourdomain].onmicrosoft.com`
- Password: [Displayed in setup output]

---

## 📋 Copy-Paste Commands (Plain Text)

### Just for Deploy
```bash
cd /workspaces/cloudlearnproject
chmod +x deploy.sh
./deploy.sh
```

### Just for SSO Setup
```bash
chmod +x setup-sso.sh
./setup-sso.sh
```

### View Logs After Deployment
```bash
az webapp log tail --resource-group cloudlearn-rg --name cloudlearnapp
```

### Restart App If Needed
```bash
az webapp restart --resource-group cloudlearn-rg --name cloudlearnapp
```

---

## ⚠️ Common Issues

**Issue: "Resource not found" error**
- Solution: Wait 2-3 minutes after deploy.sh completes, resources may still be initializing

**Issue: "Can't sign in"**
- Solution: Make sure test users exist (they're created by setup-sso.sh)

**Issue: "Redirect URI mismatch"**
- Solution: This is automatically configured by setup-sso.sh

**Issue: App crashes after SSO setup**
- Solution: Restart with: `az webapp restart --resource-group cloudlearn-rg --name cloudlearnapp`

---

## 🎯 What Each Script Does

### `deploy.sh`
1. Cleans old build artifacts
2. Builds your .NET 10 app
3. Creates Azure resources (resource group, app plan, web app)
4. Deploys the application
5. Shows your live app URL

### `setup-sso.sh`
1. Creates Azure AD App Registration
2. Creates Service Principal (for OAuth)
3. Generates Client Secret (secure token)
4. Adds API permissions (User.Read)
5. Creates test user accounts
6. Saves all credentials to file
7. Optionally configures App Service

---

## 📱 Architecture

```
User (Student/Teacher)
    ↓ Visit App
CloudLearnApp (.NET 10)
    ↓ User Not Authenticated?
Azure AD (SSO Login)
    ↓ Login Success
Protected Dashboard
    ↓ User Profile & Content
Database Ready (SQL/Cosmos)
```

---

## 📞 Support

**If something goes wrong:**

1. Check logs:
```bash
az webapp log tail --resource-group cloudlearn-rg --name cloudlearnapp
```

2. Restart app:
```bash
az webapp restart --resource-group cloudlearn-rg --name cloudlearnapp
```

3. Check app status:
```bash
az webapp show --resource-group cloudlearn-rg --name cloudlearnapp --query state
```

---

## ✅ You're Ready!

Just run these two commands in order:

1. `./deploy.sh` - Deploy your app
2. `./setup-sso.sh` - Configure SSO

That's it! Your app will be live with Azure AD login.

**Questions?** Check the logs or restart the app.
