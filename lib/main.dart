import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/account_controller.dart';
import 'data/database.dart';
import 'data/exercise_pool.dart';
import 'data/pro_controller.dart';
import 'data/program_controller.dart';
import 'data/program_store.dart';
import 'data/rest_alert.dart';
import 'data/revenue_cat_store.dart';
import 'data/session_controller.dart';
import 'data/session_store.dart';
import 'data/supabase_cloud.dart';
import 'data/sync_store.dart';

void main() {
  LicenseRegistry.addLicense(() async* {
    for (final font in ['DelaGothicOne', 'Onest']) {
      yield LicenseEntryWithLineBreaks([
        font,
      ], await rootBundle.loadString('assets/fonts/$font-OFL.txt'));
    }
  });
  final db = GymDatabase();
  final alert = NotificationRestAlert();
  runApp(
    GymPalApp(
      load: () async {
        final program = await ProgramController.load(
          DatabaseProgramStore(db),
          await loadBuiltInExercises(rootBundle),
        );
        final sessions = await SessionController.load(
          DatabaseSessionStore(db),
          alert,
        );
        final account = await AccountController.load(
          await openCloud(),
          SyncStore(db),
          program,
          sessions,
        );
        return (
          program: program,
          sessions: sessions,
          account: account,
          pro: ProController(await openProStore(), account, sessions),
        );
      },
    ),
  );
}
