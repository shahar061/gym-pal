import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'app.dart';

void main() {
  LicenseRegistry.addLicense(() async* {
    for (final font in ['DelaGothicOne', 'Onest']) {
      yield LicenseEntryWithLineBreaks([
        font,
      ], await rootBundle.loadString('assets/fonts/$font-OFL.txt'));
    }
  });
  runApp(const GymPalApp());
}
