# CarDash releases

## 1.0.1 — update-test release

- **File:** `cardash-android-1.0.1.apk`
- **Version:** 1.0.1 (versionCode 13)
- **ABIs:** arm64-v8a, armeabi-v7a, x86_64
- **SHA-256:** `e7fee1eecb428d05003d01688ad561c614a392012629f96e701eb36ce972f6a7`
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
