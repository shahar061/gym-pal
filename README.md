# Gym pal

A Flutter app for Android and iOS: build a program out of workouts, then log every set and rest.

- [Designs](https://claude.ai/artifact/BVmPNM9ChqwBRtURbBAZMj)
- [Build plan](https://claude.ai/artifact/RwLqJXGadtBX2sBSuJwvFV)

Phase 1 of 6 is built: the look, the Today, Program and History tabs, and a fixed starter program.

## Run it

Needs Flutter 3.50 or newer.

```
flutter pub get
flutter run
flutter test
```

## Test builds on your phone

Every push to `main` builds an Android app and puts it on [one fixed page](https://github.com/shahar061/gym-pal/releases/tag/android-latest). Every pull request gets its own page, `android-pr-<number>`. Open the page on your phone, tap the `.apk`, and install it.

Builds are signed with a private key from the repository secrets `ANDROID_KEYSTORE_BASE64` and `ANDROID_KEYSTORE_PASSWORD` (key alias `testbuilds`), so new versions install over old ones. To sign the same way on a computer, put the keystore and a `key.properties` (`storeFile`, `storePassword`, `keyAlias`, `keyPassword`) in `android/`. Git ignores both.

## Fonts

Dela Gothic One (cut down to Latin letters) and Onest, both under the SIL Open Font License. The licenses are in `assets/fonts`.
