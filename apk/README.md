# apk/

## Download ClassConnect Android APK

- **Latest Release APK (Direct Download):** https://github.com/SOCS-Elite-WR-2027/24BCS060/releases/tag/latest-apk
- **Build Status (GitHub Actions):** https://github.com/SOCS-Elite-WR-2027/24BCS060/actions
- **Live Web Preview:** https://socs-elite-wr-2027.github.io/24BCS060/

---

Release APKs are built automatically by `.github/workflows/build-apk.yml` and published to **GitHub Releases** (instead of committing large binaries to Git).

To build locally:

```powershell
cd ..\Source-Code
flutter build apk --release
Copy-Item ..\Source-Code\build\app\outputs\flutter-apk\app-release.apk .\<app_name>-1.0.0.apk
```

Install on a connected phone with `adb install -r <file>.apk`, or with
`flutter install` from `Source-Code/`.

Release builds currently use the Flutter debug signing config. Configure a production
keystore before publishing to a store.
