# android_overlay

The repository holds no `android/` directory. CI regenerates the Flutter
platform scaffolding with `flutter create`, then copies this folder over it.

Only the files this app actually needs to change live here:

| File | Why it is overridden |
|---|---|
| `app/src/main/AndroidManifest.xml` | Alarm, full-screen-intent and boot permissions; `showWhenLocked` and `turnScreenOn` on the activity; no `INTERNET`; backup switched off. |
| `app/src/main/kotlin/.../MainActivity.kt` | Wakes the screen and dismisses the keyguard when a full-screen intent arrives. |
| `app/src/main/res/xml/data_extraction_rules.xml` | Keeps the work list out of cloud backup and device transfer. |

Everything else (Gradle files, icons, themes) is whatever `flutter create`
generates for the pinned Flutter version, so the scaffold cannot drift out of
step with the SDK.
