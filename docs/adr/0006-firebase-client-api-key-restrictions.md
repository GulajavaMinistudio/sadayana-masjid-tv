# 0006 - Firebase Client API Key Restrictions and Committed Configuration Policy

**Date:** 2026-12-10  
**Status:** Accepted  

## Context
Running `flutterfire configure --project=mqotulkhoir7 --platforms=android,web --yes` writes platform-specific client Firebase configurations (`DefaultFirebaseOptions.android` and `DefaultFirebaseOptions.web`) into `lib/firebase_options.dart` alongside `android/app/google-services.json`. Because Firebase client `apiKey` strings match the standard Google API key prefix (`AIza...`), committing them to GitHub triggers GitHub Secret Scanning alerts (`Google API Key`).

However, externalizing Firebase client `apiKey` values into `--dart-define` environment flags or `.gitignore` only removes the literals from source control — it does **not** keep them secret at runtime. Both Flutter Web (`build/web/main.dart.js` hosted publicly on GitHub Pages) and release Android APKs necessarily compile client Firebase options into public client artifacts inspectable via browser DevTools or APK decompilation.

## Decision
- Keep generated client Firebase configuration (`lib/firebase_options.dart` and `android/app/google-services.json`) committed in version control so local runs, `flutter test`, `flutter build web`, and `flutter build apk` remain zero-config and reproducible without `--dart-define-from-file` flags.
- Enforce security at the **Google Cloud Console** provider boundary (`mqotulkhoir7` $\rightarrow$ *APIs & Services $\rightarrow$ Credentials*):
  - **Web API Key (`DefaultFirebaseOptions.web`):** Restrict **Application restrictions** to **Websites (HTTP referrers)** matching `https://gulajavaministudio.github.io/miqotul-khoir-tv-masjid-web/*` (plus `http://localhost:*/*` when local debugging is needed), and limit **API restrictions** exclusively to active Firebase client APIs (Analytics / Installations).
  - **Android API Key (`DefaultFirebaseOptions.android`):** Restrict **Application restrictions** to **Android apps** bound to package `gulajava.mini.miqotul_khoir_tv` and its signing SHA-1 certificate fingerprints, and limit **API restrictions** exclusively to active Firebase/Crashlytics client APIs.
- Keep true private credentials (such as Android release keystore files and `android/signing.properties`, ref. `docs/ARCHITECTURE.md` §8.6 `EX-001`) strictly excluded from git. Never commit service-account JSONs or server admin secrets.
- Resolve GitHub Secret Scanning alerts for committed client Firebase keys (`DefaultFirebaseOptions.*`) only **after** confirming both Google Cloud application and API restrictions are active in the Console.

## Consequences
- Preserves zero-flag `flutter run`, `flutter build web --release`, and `flutter build apk` workflows for all **DKM** maintainers and contributors.
- Prevents unauthorized third-party sites or unrelated Google Cloud API quota consumption even though client Firebase identifiers are publicly observable in `main.dart.js` and APKs.
- Any new Web hosting domain/subpath or rotated Android release keystore SHA-1 requires updating the corresponding API key restriction allowlist in Google Cloud Console before publishing.
