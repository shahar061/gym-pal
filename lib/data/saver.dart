import 'package:flutter/foundation.dart';

/// Writes changes to storage one write at a time. Changes made during a write
/// are merged into the next one, so quick taps on a stepper don't pile up.
class Saver {
  Saver({required this.write, required this.onChanged, this.onSaved});

  /// Writes whatever is unsaved. On an error, that must stay marked as unsaved,
  /// so the next [save] tries it again.
  final Future<void> Function() write;

  /// Called when [failed] changes.
  final VoidCallback onChanged;

  /// Called when everything has reached storage.
  final VoidCallback? onSaved;

  bool _failed = false;
  bool _pending = false;
  Future<void>? _running;

  /// True when the last write didn't reach storage.
  bool get failed => _failed;

  /// Completes once nothing is being written.
  Future<void> get idle => _running ?? Future.value();

  void save() {
    _pending = true;
    _running ??= _run().whenComplete(() => _running = null);
  }

  Future<void> _run() async {
    // Let the current edit finish, so edits made together are saved together.
    await null;
    var failed = false;
    while (_pending) {
      _pending = false;
      try {
        await write();
        failed = false;
      } catch (error, stack) {
        failed = true;
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: error,
            stack: stack,
            library: 'gym_pal',
          ),
        );
      }
    }
    if (failed != _failed) {
      _failed = failed;
      onChanged();
    }
    if (!failed) onSaved?.call();
  }
}
