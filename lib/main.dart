import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/database.dart';
import 'data/exercise_pool.dart';
import 'data/program_controller.dart';
import 'data/program_store.dart';

void main() {
  LicenseRegistry.addLicense(() async* {
    for (final font in ['DelaGothicOne', 'Onest']) {
      yield LicenseEntryWithLineBreaks([
        font,
      ], await rootBundle.loadString('assets/fonts/$font-OFL.txt'));
    }
  });
  final store = DatabaseProgramStore(GymDatabase());
  runApp(
    GymPalApp(
      load: () async =>
          ProgramController.load(store, await loadBuiltInExercises(rootBundle)),
    ),
  );
}
