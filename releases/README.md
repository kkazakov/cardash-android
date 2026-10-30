# CarDash releases

## 1.0.3 — Speed and temperature cards

- **File:** `cardash-android-1.0.3.apk`
- **Version:** 1.0.3 (versionCode 15)
- **ABIs:** arm64-v8a, armeabi-v7a, x86_64
- **SHA-256:** `3106540af2254b7eb7717bb95a5a61d8b7c9680fb2230711c624c5846e9bc209`
- **Signing:** debug key matching the 1.0.0–1.0.2 releases.
- **Changes:** splits Settings into **OBD-II**, **Speed** and **Temperature**
  cards; adds independent show/hide switches plus OBD-II/GPS and OBD-II/weather
  source switches; limits the long-press hint to the first ten minutes after a
  fresh installation and never shows it again after an upgrade.

## 1.0.2 — Bluetooth settings action

- **File:** `cardash-android-1.0.2.apk`
- **Version:** 1.0.2 (versionCode 14)
- **ABIs:** arm64-v8a, armeabi-v7a, x86_64
- **SHA-256:** `9cecb410c9d6af6e83f13c63d3c9839614f03505ccb47682b646a1e461da916c`
- **Changes:** adds **Open Bluetooth settings** when Bluetooth is off; no changes
  to the update installer.

## 1.0.1 — update-test release

- **File:** `cardash-android-1.0.1.apk`
- **Version:** 1.0.1 (versionCode 13)
- **ABIs:** arm64-v8a, armeabi-v7a, x86_64
- **SHA-256:** `f229414c8c406a2f6754f9ee1ccc4763ba1742acd277765962b61ecaaf356329`
- **Changes:** version bump only; no functional changes from the 1.0.0 updater build.
- The in-app Updates action downloads this APK and opens Android’s installer; the
  user still confirms the installation and allows unknown-app installs once.

## 1.0.0 — first universal release

- **File:** `cardash-android-1.0.0.apk`
- **Version:** 1.0.0 (versionCode 12)
- **SHA-256:** `9a75258e14432d74eedb866ac4043179496234c252a877d25b709c2a2ff4d9a2`
- **Source:** commit `d28bfea`

The release is published at:
<https://git.krasi.net/kkazakov/car-interface-android/releases>

Gogs limits release attachments to 32 MB, so these 54 MB universal APKs are
linked directly from the repository rather than attached to the release.

This is a single universal APK containing all supported Android ABIs. It is
signed with the project's existing debug signing configuration, so it is suitable
for sideloading and local testing but is **not** a Play Store/production-signed
artifact.

Install with:

```bash
adb install -r cardash-android-1.0.0.apk
```

Verify the download with:

```bash
sha256sum -c cardash-android-1.0.0.apk.sha256
```
