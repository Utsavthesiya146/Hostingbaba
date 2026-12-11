# Hosting Baba — GitHub to App Store Connect / TestFlight & Play Store Guide

## 1. Direct TestFlight Upload via GitHub Actions (Using Your Existing `.p8`, `.p12`, and `Hosting_Baba.mobileprovision`)

Repository: `https://github.com/Utsavthesiya146/Hostingbaba`
Workflow file: `.github/workflows/ios-release.yml`
Configured Bundle ID: `com.hostingbaba.app`
Configured Team ID: `VX698YBG86` (`Harri Kumar`, verified from `Hosting_Baba.mobileprovision`)

### Step A: Create App in App Store Connect (New App modal)
1. **Platforms:** `iOS`
2. **Name:** `Hosting Baba`
3. **Primary Language:** `English (U.S.)` (or `English (U.K.)`)
4. **Bundle ID:** `com.hostingbaba.app`
5. **SKU:** `hostingbaba-app-01`
6. **User Access:** `Full Access`
7. Click **Create**.

### Step B: Add These 6 Secrets to GitHub
Open `https://github.com/Utsavthesiya146/Hostingbaba/settings/secrets/actions` -> **New repository secret**:

| Secret Name | Value |
|---|---|
| `APPSTORE_ISSUER_ID` | `f1ae88c3-a7a4-4bb4-b3c1-6e7f7cef4ae1` |
| `APPSTORE_KEY_ID` | `V9U66N3N34` (your `GitHubActions` key, or `Q5TLJFB62Y` for `HerJobs`) |
| `APPSTORE_PRIVATE_KEY` | Full contents of your `.p8` file (or its Base64 string) |
| `BUILD_CERTIFICATE_BASE64` | Base64 of your existing `.p12` file |
| `P12_PASSWORD` | Password of your `.p12` file (leave blank / omit if `.p12` has no password) |
| `PROVISIONING_PROFILE_BASE64` | Base64 of `Hosting_Baba.mobileprovision` |

*(Optional: `APPLE_TEAM_ID` = `VX698YBG86` — already defaulted in the project and workflow.)*

### Quick PowerShell Command on Windows to Copy Base64 to Clipboard
Run these in `d:\HB\Hosting Baba app` (or pass your `.p12` path):
```powershell
# 1. Copy Hosting_Baba.mobileprovision Base64 to clipboard:
[Convert]::ToBase64String([IO.File]::ReadAllBytes("Hosting_Baba.mobileprovision")) | Set-Clipboard

# 2. Copy your .p12 Base64 to clipboard (replace path with your .p12 file):
[Convert]::ToBase64String([IO.File]::ReadAllBytes("C:\path\to\your_cert.p12")) | Set-Clipboard
```

### Step C: Run Workflow -> Direct to TestFlight
1. Open `https://github.com/Utsavthesiya146/Hostingbaba/actions`
2. Click **iOS App Store & TestFlight Release** -> **Run workflow**
3. GitHub builds & signs the `.ipa` on `macos-latest` and uploads it directly to **App Store Connect -> TestFlight**!

---

## 2. Android Play Store Build Files (Local)
- **Play Store Bundle (`.aab`):** `release_output/Hosting-Baba-v1.0.0-playstore.aab`
- **Direct Install APK (`.apk`):** `release_output/Hosting-Baba-v1.0.0-release.apk`
- **Upload Keystore Backup:** Keep `android/app/hosting-baba-upload.jks` and `android/key.properties` backed up safely outside Git.
