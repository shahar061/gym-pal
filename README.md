# Gym pal

A Flutter app for Android and iOS: build a program out of workouts, then log every set and rest.

- [Designs](https://claude.ai/artifact/BVmPNM9ChqwBRtURbBAZMj)
- [Build plan](https://claude.ai/artifact/RwLqJXGadtBX2sBSuJwvFV)

Phases 1 to 3 of 6 are built: the look and main tabs, the program builder, and workout logging with a rest timer. Everything is saved on the phone and works without a signal.

## Run it

Needs Flutter 3.50 or newer.

```
flutter pub get
flutter run
flutter test
```

After changing the tables in `lib/data/database.dart`, raise `schemaVersion`, add a migration, and run:

```
dart run build_runner build
dart run drift_dev schema dump lib/data/database.dart drift_schemas/
dart run drift_dev schema generate drift_schemas/ test/generated_migrations/
```

## Exercises

The built-in pool comes from [free-exercise-db](https://github.com/yuhonas/free-exercise-db), which is in the public domain. Stretches and cardio are left out. Never change an exercise's id: saved programs point to it. To rebuild the list from that project's `dist/exercises.json`:

```
dart run tool/build_exercises.dart path/to/exercises.json
```

## Test builds on your phone

Every push to `main` builds an Android app and puts it on [one fixed page](https://github.com/shahar061/gym-pal/releases/tag/android-latest). Every pull request gets its own page, `android-pr-<number>`. Open the page on your phone, tap the `.apk`, and install it.

Builds are signed with a private key from the repository secrets `ANDROID_KEYSTORE_BASE64` and `ANDROID_KEYSTORE_PASSWORD` (key alias `testbuilds`), so new versions install over old ones. To sign the same way on a computer, put the keystore and a `key.properties` (`storeFile`, `storePassword`, `keyAlias`, `keyPassword`) in `android/`. Git ignores both.

## Fonts

Dela Gothic One (cut down to Latin letters) and Onest, both under the SIL Open Font License. The licenses are in `assets/fonts`.
