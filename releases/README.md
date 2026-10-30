# CarDash 1.0.0 — universal Android release

- **File:** `cardash-android-1.0.0.apk`
- **Package:** `com.wasp.cardash_launcher`
- **Version:** 1.0.0 (versionCode 12)
- **Size:** 54M
- **ABIs:** arm64-v8a, armeabi-v7a, x86_64
- **SHA-256:** `9a75258e14432d74eedb866ac4043179496234c252a877d25b709c2a2ff4d9a2`
- **Source:** commit `d28bfea`

The release is published at:
<https://git.krasi.net/kkazakov/car-interface-android/releases>

Gogs limits release attachments to 32 MB, so this 54 MB universal APK is linked
directly from the repository rather than attached to the release.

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
