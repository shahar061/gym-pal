import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/exercise.dart';
import '../theme/gym_theme.dart';
import 'lifter_motion.dart';
import 'lifter_stage.dart';

/// Paints one moment of an exercise.
class LifterPainter extends CustomPainter {
  LifterPainter({
    required this.motion,
    required this.exercise,
    required this.colors,
    required this.rep,
    required this.yaw,
    this.turns = false,
  }) : super(repaint: Listenable.merge([rep, yaw]));

  final Motion motion;
  final Exercise exercise;
  final LifterColors colors;

  /// How far into the rep, from 0 to 1.
  final Animation<double> rep;

  /// The side it is seen from, in degrees.
  final ValueNotifier<double> yaw;

  /// Leaves room to be seen from every side, so it keeps its size when turned.
  final bool turns;

  late final Rect _room = _measure();

  @override
  void paint(Canvas canvas, Size size) {
    // Too small to make out.
    if (size.height < 90 || size.isEmpty) return;
    final now = motion.at(rep.value);
    Color glow(Color rest, Color full) => Color.lerp(rest, full, now.work)!;
    final stage = _stage(now.reach, yaw.value, {
      for (final m in exercise.helping)
        m: glow(colors.helpingRest, colors.helping),
      for (final m in exercise.main) m: glow(colors.mainRest, colors.main),
    });
    final scale = math.min(
      size.width / _room.width,
      size.height / _room.height,
    );
    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2)
      ..scale(scale)
      ..translate(-_room.center.dx, -_room.center.dy);
    stage.paint(canvas);
    canvas.restore();
  }

  Stage _stage(double reach, double yaw, Map<BodyMuscle, Color> working) {
    final stage = Stage(yaw: yaw, colors: colors)
      ..mat(motion.mat.$1, motion.mat.$2, motion.matWidth);
    final body = motion.body(reach);
    motion.gear(stage, body);
    return stage..lifter(body, working);
  }

  Rect _measure() {
    Rect? room;
    for (final side in [
      if (turns)
        for (var i = 0; i < 12; i++) i * 30.0
      else
        motion.yaw,
    ]) {
      for (final reach in [0.0, .25, .5, .75, 1.0]) {
        final bounds = _stage(reach, side, const {}).bounds;
        room = room?.expandToInclude(bounds) ?? bounds;
      }
    }
    return room!;
  }

  @override
  bool shouldRepaint(LifterPainter old) =>
      old.motion != motion ||
      old.exercise != exercise ||
      old.colors != colors ||
      old.turns != turns;
}

/// Runs the reps, unless the phone is set to show less motion.
mixin _Reps<T extends StatefulWidget>
    on State<T>, SingleTickerProviderStateMixin<T> {
  Motion get motion;

  late final reps = AnimationController(
    vsync: this,
    duration: motion.duration,
    // Someone who presses play wants to see it at its normal speed.
    animationBehavior: AnimationBehavior.preserve,
  );
  bool? _still;

  bool get playing => reps.isAnimating;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.disableAnimationsOf(context);
    if (still == _still) return;
    _still = still;
    still ? reps.stop() : play();
  }

  void play() => reps.repeat();

  @override
  void dispose() {
    reps.dispose();
    super.dispose();
  }
}

/// How to do an exercise, on a card with controls to pause and turn it.
class LifterCard extends StatefulWidget {
  const LifterCard({
    super.key,
    required this.motion,
    required this.exercise,
    required this.color,
  });

  final Motion motion;
  final Exercise exercise;

  /// The color of the working muscles.
  final Color color;

  @override
  State<LifterCard> createState() => _LifterCardState();
}

class _LifterCardState extends State<LifterCard>
    with SingleTickerProviderStateMixin, _Reps {
  @override
  Motion get motion => widget.motion;

  late final _yaw = ValueNotifier(widget.motion.yaw);

  @override
  void dispose() {
    _yaw.dispose();
    super.dispose();
  }

  void _turn(double yaw) => _yaw.value = (yaw + 180) % 360 - 180;

  @override
  Widget build(BuildContext context) => Material(
    color: GymColors.white,
    borderRadius: BorderRadius.circular(22),
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          GestureDetector(
            excludeFromSemantics: true,
            onHorizontalDragUpdate: (drag) =>
                _turn(_yaw.value + drag.delta.dx * .6),
            child: Semantics(
              image: true,
              label: 'How to do it: ${widget.exercise.name}',
              child: CustomPaint(
                size: const Size(double.infinity, 270),
                painter: LifterPainter(
                  motion: widget.motion,
                  exercise: widget.exercise,
                  colors: LifterColors.onWhite(widget.color),
                  rep: reps,
                  yaw: _yaw,
                  turns: true,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const SizedBox(width: 8),
              Expanded(
                flex: 5,
                child: ExcludeSemantics(
                  child: AnimatedBuilder(
                    animation: reps,
                    builder: (context, _) => FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        widget.motion.at(reps.value).cue,
                        style: displayStyle(20),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: 6,
                child: ValueListenableBuilder(
                  valueListenable: _yaw,
                  builder: (context, yaw, _) => Slider(
                    min: -180,
                    max: 180,
                    value: yaw,
                    activeColor: widget.color,
                    inactiveColor: GymColors.chalk,
                    semanticFormatterCallback: (v) => 'Turned ${v.round()}°',
                    onChanged: _turn,
                  ),
                ),
              ),
              IconButton.filled(
                tooltip: playing ? 'Pause' : 'Play',
                style: IconButton.styleFrom(
                  fixedSize: const Size.square(48),
                  backgroundColor: GymColors.ink,
                  foregroundColor: GymColors.white,
                ),
                onPressed: () => setState(() {
                  playing ? reps.stop() : play();
                }),
                icon: Icon(
                  playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

/// The same animation on a background of [color], as large as fits.
class LifterOnColor extends StatefulWidget {
  const LifterOnColor({
    super.key,
    required this.motion,
    required this.exercise,
    required this.color,
  });

  final Motion motion;
  final Exercise exercise;
  final PlateColor color;

  @override
  State<LifterOnColor> createState() => _LifterOnColorState();
}

class _LifterOnColorState extends State<LifterOnColor>
    with SingleTickerProviderStateMixin, _Reps {
  @override
  Motion get motion => widget.motion;

  late final _yaw = ValueNotifier(widget.motion.yaw);

  @override
  void dispose() {
    _yaw.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: LifterPainter(
      motion: widget.motion,
      exercise: widget.exercise,
      colors: LifterColors.onColor(widget.color),
      rep: reps,
      yaw: _yaw,
    ),
  );
}
