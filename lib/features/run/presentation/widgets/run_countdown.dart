import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class RunCountdown extends StatefulWidget {
  const RunCountdown({
    super.key,
    required this.duration,
    required this.onFinished,
  });

  final Duration duration;
  final VoidCallback onFinished;

  @override
  State<RunCountdown> createState() => _RunCountdownState();
}

const _numberDuration = Duration(milliseconds: 180);

class _RunCountdownState extends State<RunCountdown>
    with SingleTickerProviderStateMixin {
  static const _ringGap = 28.0;
  static const _numberBoxSize = 25.0;
  static const _ringSize = _numberBoxSize + _ringGap * 2;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );

  late final ValueNotifier<int> _secondsLeft = ValueNotifier(_totalSeconds);

  int get _totalSeconds => widget.duration.inSeconds;

  @override
  void initState() {
    super.initState();
    _controller
      ..addListener(_updateSecondsLeft)
      ..addStatusListener(_onStatusChanged)
      ..forward();
  }

  void _updateSecondsLeft() {
    final elapsed = (_controller.value * _totalSeconds).floor();
    final secondsLeft = _totalSeconds - elapsed;
    if (secondsLeft >= 1 && secondsLeft != _secondsLeft.value) {
      _secondsLeft.value = secondsLeft;
    }
  }

  void _onStatusChanged(AnimationStatus status) {
    if (status == AnimationStatus.completed) widget.onFinished();
  }

  @override
  void dispose() {
    _controller.dispose();
    _secondsLeft.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Center(
        child: SizedBox.square(
          dimension: _ringSize,
          child: Stack(
            alignment: Alignment.center,
            children: [
              ExcludeSemantics(
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (_, _) => CircularProgressIndicator(
                    value: 1 - _controller.value,
                    strokeWidth: 4,
                    strokeCap: StrokeCap.round,
                    color: AppColors.accent,
                    backgroundColor: AppColors.progressTrack,
                  ),
                ),
              ),
              SizedBox.square(
                dimension: _numberBoxSize,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: ValueListenableBuilder<int>(
                    valueListenable: _secondsLeft,
                    builder: (_, seconds, _) =>
                        _CountdownNumber(seconds: seconds),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CountdownNumber extends StatelessWidget {
  const _CountdownNumber({required this.seconds});

  final int seconds;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      label: 'A corrida começa em $seconds',
      child: ExcludeSemantics(
        child: AnimatedSwitcher(
          duration: _numberDuration,
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween(begin: 0.82, end: 1.0).animate(animation),
              child: child,
            ),
          ),
          child: Text(
            '$seconds',
            key: ValueKey(seconds),
            style: AppTextStyles.countdown,
          ),
        ),
      ),
    );
  }
}
