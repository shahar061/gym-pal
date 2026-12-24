import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/session_controller.dart';
import '../models/session.dart';
import '../session_scope.dart';

/// Reads something about finished workouts, and reads it again when one is
/// added, changed or deleted.
class HistoryLoader<T> extends StatefulWidget {
  const HistoryLoader({super.key, required this.load, required this.builder});

  final Future<T> Function(SessionController sessions) load;
  final Widget Function(BuildContext context, T data) builder;

  @override
  State<HistoryLoader<T>> createState() => _HistoryLoaderState<T>();
}

class _HistoryLoaderState<T> extends State<HistoryLoader<T>> {
  List<SessionSummary>? _loadedFor;
  (T,)? _data;
  bool _failed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final history = SessionScope.of(context).history;
    if (!identical(history, _loadedFor)) unawaited(_load());
  }

  Future<void> _load() async {
    final sessions = SessionScope.of(context);
    final history = _loadedFor = sessions.history;
    (T,)? data;
    try {
      data = (await widget.load(sessions),);
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack, library: 'gym_pal'),
      );
    }
    // Something newer is already on its way.
    if (!mounted || !identical(history, _loadedFor)) return;
    setState(() {
      _failed = data == null;
      _data = data ?? _data;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_data case (final data,)) return widget.builder(context, data);
    if (!_failed) return const SizedBox.expand();
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            spacing: 16,
            children: [
              Text(
                'Your workouts are safe, but they couldn’t be read just now.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              FilledButton(onPressed: _load, child: const Text('Try again')),
            ],
          ),
        ),
      ),
    );
  }
}
