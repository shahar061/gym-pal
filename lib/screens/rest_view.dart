import 'dart:async';
import 'dart:math' as math;

import 'package:clock/clock.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/session.dart';
import '../session_scope.dart';
import '../theme/gym_theme.dart';
import '../widgets/clock_text.dart';
import '../widgets/counts.dart';
import 'train_screen.dart';

/// The whole screen drains while you rest.
class RestView extends StatefulWidget {
  const RestView({
    super.key,
    required this.rest,
    required this.color,
    required this.next,
    required this.onChangeExercise,
  });

  final Rest rest;
  final PlateColor color;
  final SessionExercise next;
  final VoidCallback onChangeExercise;

  @override
  State<RestView> createState() => _RestViewState();
}

class _RestViewState extends State<RestView> {
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.disableAnimationsOf(context);
    _timer?.cancel();
    // Only redraws. The time left always comes from the clock, so a locked
    // phone can't slow it down.
    _timer = Timer.periodic(
      Duration(milliseconds: still ? 1000 : 100),
      (_) => _tick(),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _tick() {
    if (widget.rest.left(clock.now()) > Duration.zero) return setState(() {});
    _timer?.cancel();
    HapticFeedback.heavyImpact();
    SessionScope.of(context).restOver();
  }

  @override
  Widget build(BuildContext context) {
    final sessions = SessionScope.of(context);
    final left = widget.rest.left(clock.now());
    final level = left.inMilliseconds / widget.rest.total.inMilliseconds;
    // Rounded up, so it shows 0:01 until it is really over.
    final shown = Duration(seconds: (left.inMilliseconds / 1000).ceil());
    final suggestion = sessions.suggestion(widget.next);
    final warmUp = sessions.warmUp(widget.next);
    final number = widget.next.logged.length + 1;
    final setLabel = number > widget.next.sets
        ? 'Extra set'
        : 'Set $number of ${widget.next.sets}';
    final (label, set) = warmUp == null
        ? (setLabel, suggestion)
        : (
            'Warm-up ${warmUp.done + 1} of ${warmUp.sets.length}',
            warmUp.sets[warmUp.done],
          );

    Widget layer(Color color) => _Layer(
      color: color,
      time: shown,
      next: widget.next.name,
      detail: '$label, ${setText(set.kg, set.reps)}',
      onChangeExercise: widget.onChangeExercise,
    );

    return ColoredBox(
      color: GymColors.chalk,
      child: Column(
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                layer(GymColors.ink),
                // The same text again, in the color that reads on the fill.
                // Taps and screen readers use the layer below.
                IgnorePointer(
                  child: ExcludeSemantics(
                    child: ClipRect(
                      clipper: _Level(level),
                      child: ColoredBox(
                        color: widget.color.fill,
                        child: layer(widget.color.onFill),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          ColoredBox(
            color: widget.color.fill,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 10,
                  children: [
                    if (sessions.alertsOff)
                      FilledButton.icon(
                        style: secondaryButtonStyle(),
                        onPressed: sessions.turnOnAlerts,
                        icon: const Icon(Icons.notifications_none_rounded),
                        label: const Text(
                          'Alert me when rest is over',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    Row(
                      spacing: 10,
                      children: [
                        _adjust(-15, '15 seconds less'),
                        _adjust(15, '15 seconds more'),
                        Expanded(
                          child: FilledButton(
                            onPressed: sessions.skipRest,
                            child: const Text(
                              'Skip rest',
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _adjust(int seconds, String label) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    onTap: () => _add(seconds),
    child: FilledButton(
      style: secondaryButtonStyle().merge(
        FilledButton.styleFrom(
          minimumSize: const Size(76, 60),
          padding: const EdgeInsets.symmetric(horizontal: 8),
        ),
      ),
      onPressed: () => _add(seconds),
      child: Text(
        seconds < 0 ? '−${-seconds}' : '+$seconds',
        textScaler: TextScaler.noScaling,
      ),
    ),
  );

  void _add(int seconds) =>
      SessionScope.of(context).adjustRest(Duration(seconds: seconds));
}

class _Layer extends StatelessWidget {
  const _Layer({
    required this.color,
    required this.time,
    required this.next,
    required this.detail,
    required this.onChangeExercise,
  });

  final Color color;
  final Duration time;
  final String next;
  final String detail;
  final VoidCallback onChangeExercise;

  static const _inset = EdgeInsets.symmetric(horizontal: 24);

  @override
  Widget build(BuildContext context) {
    final body = TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w500,
      color: color,
    );
    return Material(
      type: MaterialType.transparency,
      child: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, box) => FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: box.maxWidth,
              // Both layers must match, so on a low screen the content shrinks
              // instead of scrolling.
              height: math.max(box.maxHeight, _minHeight(context)),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: _inset,
                    child: Text('Rest', style: displayStyle(34, color: color)),
                  ),
                  Padding(
                    padding: _inset,
                    child: Semantics(
                      label: '${clockTime(time)} left',
                      excludeSemantics: true,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: ClockText(
                          time,
                          style: displayStyle(124, color: color),
                        ),
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: _inset,
                        child: Text('Next', style: body),
                      ),
                      ExerciseButton(
                        name: next,
                        size: 26,
                        color: color,
                        onTap: onChangeExercise,
                      ),
                      Padding(
                        padding: _inset,
                        child: Text(detail, style: body),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static double _minHeight(BuildContext context) =>
      140 + MediaQuery.textScalerOf(context).scale(200);
}

/// Keeps the bottom part of its child.
class _Level extends CustomClipper<Rect> {
  const _Level(this.level);

  final double level;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(0, size.height * (1 - level), size.width, size.height);

  @override
  bool shouldReclip(_Level old) => old.level != level;
}
