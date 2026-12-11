# Hosting Baba — GitHub to App Store Connect / TestFlight & Play Store Guide

## 1. Direct TestFlight Upload via GitHub Actions (No Mac Needed!)

Repository: `https://github.com/Utsavthesiya146/Hostingbaba`
Workflow file: `.github/workflows/ios-release.yml`

### Step A: Register Bundle ID & Create App in App Store Connect
1. Open **Certificates, Identifiers & Profiles** -> **Identifiers** -> `+` -> **App IDs** -> **App**:
   - **Description:** `Hosting Baba`
   - **Bundle ID (Explicit):** `com.hostingbaba.app`
   - Click **Continue** -> **Register**.
2. Open **App Store Connect** -> **Apps** -> **New App** (your open modal!):
   - **Platforms:** `iOS`
   - **Name:** `Hosting Baba`
   - **Primary Language:** `English (U.S.)` (or `English (U.K.)`)
   - **Bundle ID:** `com.hostingbaba.app`
   - **SKU:** `hostingbaba-app-01`
   - **User Access:** `Full Access`
   - Click **Create**.

### Step B: Get App Store Connect API Key & Team ID
1. In **App Store Connect** -> **Users and Access** -> **Integrations** -> **App Store Connect API** (Team Keys):
   - Click `+` (Generate API Key)
   - **Name:** `GitHub Actions TestFlight`
   - **Access:** `App Manager` (or `Admin`)
   - Click **Generate**, then note:
     - **Issuer ID** (at top of page)
     - **Key ID** (shown on the key row)
     - **Download API Key** (`AuthKey_XXXX.p8` — open it in Notepad and copy all text!)
2. Find your **Team ID** (10 characters, e.g., `A1B2C3D4E5`) in Apple Developer Portal -> **Membership details**.

### Step C: Add 4 Secrets to GitHub Repository
Go to `https://github.com/Utsavthesiya146/Hostingbaba/settings/secrets/actions` -> **New repository secret** and add:

| Secret Name | Value |
|---|---|
| `APPSTORE_ISSUER_ID` | Your Issuer ID from App Store Connect |
| `APPSTORE_KEY_ID` | Your API Key ID (e.g. `2X9R4HXF34`) |
| `APPSTORE_PRIVATE_KEY` | Full content of `AuthKey_XXXX.p8` file |
| `APPLE_TEAM_ID` | Your 10-character Apple Developer Team ID |

*(Optional — only needed if your Apple Developer account already hit the maximum Distribution Certificates limit and Xcode asks for an existing `.p12`:)*
- `BUILD_CERTIFICATE_BASE64`: Base64-encoded `.p12` Distribution certificate
- `P12_PASSWORD`: Password of your `.p12` file

### Step D: Trigger Automatic TestFlight Upload
1. Go to **Actions** tab in `https://github.com/Utsavthesiya146/Hostingbaba` -> **iOS App Store & TestFlight Release** -> **Run workflow** (or simply push to `main`).
2. Within ~8–12 minutes, GitHub builds the signed `.ipa` on macOS, uploads it straight to **App Store Connect -> TestFlight**, and also saves a downloadable `.ipa` artifact.

---

## 2. Android Play Store Build Files (Local)
- **Play Store Bundle (`.aab`):** `release_output/Hosting-Baba-v1.0.0-playstore.aab`
- **Direct Install APK (`.apk`):** `release_output/Hosting-Baba-v1.0.0-release.apk`
- **Upload Keystore Backup:** Keep `android/app/hosting-baba-upload.jks` and `android/key.properties` backed up safely outside Git.
