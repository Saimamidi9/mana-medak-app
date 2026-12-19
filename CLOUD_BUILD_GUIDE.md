# Cloud APK Build Guide (GitHub Actions — Zero Local Downloads)

This project includes a ready-to-run GitHub Actions workflow at `.github/workflows/build_apk.yml` that builds `app-release.apk` in the cloud using GitHub's free Linux runners.

## Step 1: Create a GitHub Repository
1. Go to https://github.com/new and sign in (free account).
2. Repository name: `mana-medak-app` (Public or Private).
3. Click **Create repository**. *(Do NOT check "Add a README file".)*

## Step 2: Upload Your Project Files
Since Git is not installed on this PC, you can upload directly in the browser:
1. On your new empty repository page, click **"uploading an existing file"**.
2. Drag and drop everything inside `c:\Users\SAI BABA\Downloads\Mana-Medak-App` **including the hidden `.github` folder** (or upload `lib/`, `assets/`, `test/`, `pubspec.yaml`, `analysis_options.yaml`, `README.md`, and `.github/workflows/build_apk.yml`).
   - *Tip:* To see the `.github` folder in Windows File Explorer, click **View -> Show -> Hidden items**.
3. If GitHub's web uploader skips the `.github` folder, click **Add file -> Create new file**, type `.github/workflows/build_apk.yml` as the filename, paste the contents of `.github/workflows/build_apk.yml`, and click **Commit changes**.

## Step 3: Run & Download Your APK
1. Open the **Actions** tab in your GitHub repository.
2. You will see **"Build Release APK"** running automatically (or click it and press **Run workflow**).
3. Wait ~3–5 minutes for the green checkmark.
4. Click the completed workflow run, scroll down to **Artifacts**, and download **`mana-medak-release-apk`**.
5. Unzip it to get **`app-release.apk`** and install it on your Android phone!

*(No Flutter, Java, Git, or Android SDK downloads needed on your PC.)*
