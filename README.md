# Gym pal

A Flutter app for Android and iOS: build a program out of workouts, then log every set and rest.

- [Designs](https://claude.ai/artifact/BVmPNM9ChqwBRtURbBAZMj)
- [Build plan](https://claude.ai/artifact/RwLqJXGadtBX2sBSuJwvFV)

Phases 1 and 2 of 6 are built: the look, the main tabs, and the program builder. Programs are saved on the phone.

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
```

## Exercises

The built-in pool comes from [free-exercise-db](https://github.com/yuhonas/free-exercise-db), which is in the public domain. Stretches and cardio are left out. Never change an exercise's id: saved programs point to it. To rebuild the list from that project's `dist/exercises.json`:

```
dart run tool/build_exercises.dart path/to/exercises.json
```

## Fonts

Dela Gothic One (cut down to Latin letters) and Onest, both under the SIL Open Font License. The licenses are in `assets/fonts`.
