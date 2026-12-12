# Android Release QA Report

## Status: DEBUG BUILD VERIFIED; RELEASE QA BLOCKED

| Check | Result |
| --- | --- |
| `flutter analyze` | PASS — no issues |
| `flutter test` | PASS — all 19 Flutter tests |
| Android debug APK | PASS — rebuilt after changes at `build/app/outputs/flutter-apk/app-debug.apk` |
| Android release APK/AAB | BLOCKED as intended — `flutter build apk --release` failed before packaging because signing credentials are absent |
| Release signing | IMPROVED, STILL BLOCKED — release build now requires protected keystore values in environment variables; none are configured |
| Real-device smoke/performance tests | NOT RUN |
| On-device TFLite inference | NOT RUN — no model is bundled or invoked |
| Camera/gallery user-permission matrix | NOT COMPLETED |
| Secure release backend sync | BLOCKED — app supplies no auth token or explicit consent; release manifest has no INTERNET permission |

The release failure is the expected fail-closed behavior, not a successful
release build. The debug APK build proves packaging only. It does not establish model
correctness, production security, release signing, or field readiness. To
configure signing, provide `FASAL_SHIFA_KEYSTORE_PATH`,
`FASAL_SHIFA_KEYSTORE_PASSWORD`, `FASAL_SHIFA_KEY_ALIAS`, and
`FASAL_SHIFA_KEY_PASSWORD` through a protected build environment. Do not commit
the keystore or credentials. Main manifest, release network permission,
target SDK policy, package ID, and privacy behavior must be reviewed before a
signed release build.
