# Gym pal

A Flutter app for Android and iOS: build a program out of workouts, then log every set and rest.

- [Designs](https://claude.ai/artifact/BVmPNM9ChqwBRtURbBAZMj)
- [Build plan](https://claude.ai/artifact/RwLqJXGadtBX2sBSuJwvFV)

Phases 1 to 4 of 6 are built: the look and main tabs, a builder for one or more programs, workout logging with a rest timer, and accounts with backup. Everything is saved on the phone first and works without a signal or an account.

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

## Accounts and backup

Accounts live in [Supabase](https://supabase.com). While `lib/config.dart` is empty, the app runs without sign-in. To set up a server:

1. Run `supabase/migrations/*.sql` on a Supabase project.
2. In Google Cloud, create a **Web application** client ID, and an **Android** one for `com.shahar061.gym_pal` with the SHA-1 of the key that signs the app.
3. In Supabase, turn on the Google provider and enter the web client ID.
4. Put the project URL, the publishable key and the web client ID in `lib/config.dart`. They are not secrets.

The access rules have their own test, `supabase/tests/accounts.sql`, which runs on an empty Postgres database.

## Exercises

The built-in pool comes from [free-exercise-db](https://github.com/yuhonas/free-exercise-db), which is in the public domain. Stretches and cardio are left out. The app keeps each exercise's main and helping muscles for the body figure. Never change an exercise's id: saved programs point to it. To rebuild the list from that project's `dist/exercises.json`:

```
dart run tool/build_exercises.dart path/to/exercises.json
```

## Exercise animations

Every exercise in the list has a 3D animation, drawn by the app itself. Each one is two poses, sometimes with steps in between, and the gear around them, in `lib/widgets/motions/`, under the exercise's id. Exercises that look the same share one, by the list in `lib/widgets/lifter_motions.dart`. To animate another exercise, add an entry there. Exercises you make yourself only show the body figure.

## Test builds on your phone

Every push to `main` builds an Android app and puts it on [one fixed page](https://github.com/shahar061/gym-pal/releases/tag/android-latest). Every pull request gets its own page, `android-pr-<number>`. Open the page on your phone, tap the `.apk`, and install it.

Builds are signed with a private key from the repository secrets `ANDROID_KEYSTORE_BASE64` and `ANDROID_KEYSTORE_PASSWORD` (key alias `testbuilds`), so new versions install over old ones. To sign the same way on a computer, put the keystore and a `key.properties` (`storeFile`, `storePassword`, `keyAlias`, `keyPassword`) in `android/`. Git ignores both.

## Fonts

Dela Gothic One (cut down to Latin letters) and Onest, both under the SIL Open Font License. The licenses are in `assets/fonts`.
