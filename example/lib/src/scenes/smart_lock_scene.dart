import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:swipe_to_confirm/swipe_to_confirm.dart';

const _night = Color(0xFF101319);
const _panel = Color(0xFF1A1F29);
const _amber = Color(0xFFFFB547);
const _onAmber = Color(0xFF2B1A00);
const _soft = Color(0xFF8B93A5);

/// Night blue with the warm light of a porch lamp.
ThemeData smartLockTheme() => ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: _amber,
    brightness: Brightness.dark,
    primary: _amber,
    onPrimary: _onAmber,
    surface: _night,
  ),
  scaffoldBackgroundColor: _night,
  navigationBarTheme: NavigationBarThemeData(
    backgroundColor: const Color(0xFF0B0E13),
    indicatorColor: _amber.withValues(alpha: 0.16),
    elevation: 0,
  ),
);

/// Opening a smart lock: a custom thumb (a key that turns as you swipe),
/// a shimmer and an automatic reset.
class SmartLockScene extends StatefulWidget {
  const SmartLockScene({super.key});

  @override
  State<SmartLockScene> createState() => _SmartLockSceneState();
}

class _SmartLockSceneState extends State<SmartLockScene> {
  SwipeToConfirmStatus _status = SwipeToConfirmStatus.idle;

  bool get _open => _status == SwipeToConfirmStatus.success;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: Stack(
        children: [
          // The porch light: a warm glow behind the lock that grows when the
          // door opens.
          Positioned.fill(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOutCubic,
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.3),
                  radius: _open ? 1.0 : 0.7,
                  colors: [
                    _amber.withValues(alpha: _open ? 0.2 : 0.05),
                    _amber.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Front door',
                          style: text.headlineMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ),
                      const Icon(Icons.battery_5_bar_rounded, color: _soft),
                      Text(
                        '82%',
                        style: text.bodyMedium?.copyWith(color: _soft),
                      ),
                    ],
                  ),
                  Expanded(
                    child: Center(child: _LockFace(open: _open)),
                  ),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: Text(
                      _open
                          ? 'Locks again in a few seconds'
                          : 'Last opened at 18:42 by Daniyar',
                      key: ValueKey(_open),
                      textAlign: TextAlign.center,
                      style: text.bodyMedium?.copyWith(color: _soft),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SwipeToConfirm(
                    text: 'Swipe to unlock',
                    height: 68,
                    thumbPadding: 6,
                    shimmer: true,
                    trackColor: _panel,
                    progressColor: _amber.withValues(alpha: 0.16),
                    shimmerColor: Colors.white,
                    textStyle: const TextStyle(
                      color: _soft,
                      fontWeight: FontWeight.w500,
                    ),
                    resetAfterSuccess: const Duration(seconds: 4),
                    onStatusChanged: (status) =>
                        setState(() => _status = status),
                    onConfirm: () =>
                        Future<void>.delayed(const Duration(milliseconds: 700)),
                    thumbBuilder: (context, status, progress) =>
                        _KeyThumb(status: status, progress: progress),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LockFace extends StatelessWidget {
  const _LockFace({required this.open});

  final bool open;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            _Ripple(play: open),
            AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOutCubic,
              width: 196,
              height: 196,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: open ? _amber.withValues(alpha: 0.12) : _panel,
                border: Border.all(
                  color: open ? _amber : Colors.white.withValues(alpha: 0.08),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: _amber.withValues(alpha: open ? 0.28 : 0),
                    blurRadius: 60,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, animation) =>
                    ScaleTransition(scale: animation, child: child),
                child: Icon(
                  open ? Icons.lock_open_rounded : Icons.lock_rounded,
                  key: ValueKey(open),
                  size: 76,
                  color: open ? _amber : Colors.white.withValues(alpha: 0.85),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: Text(
            open ? 'Unlocked' : 'Locked',
            key: ValueKey(open),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: open ? _amber : Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _KeyThumb extends StatelessWidget {
  const _KeyThumb({required this.status, required this.progress});

  final SwipeToConfirmStatus status;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final child = switch (status) {
      SwipeToConfirmStatus.loading => const SizedBox.square(
        dimension: 22,
        child: CircularProgressIndicator(strokeWidth: 2.5, color: _onAmber),
      ),
      SwipeToConfirmStatus.success => const Icon(
        Icons.lock_open_rounded,
        color: _onAmber,
      ),
      // The key turns a quarter as the thumb travels.
      _ => Transform.rotate(
        angle: progress * math.pi / 2,
        child: const Icon(Icons.key_rounded, color: _onAmber),
      ),
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _amber,
        boxShadow: [
          BoxShadow(
            color: _amber.withValues(alpha: 0.15 + progress * 0.35),
            blurRadius: 12 + progress * 20,
          ),
        ],
      ),
      child: Center(child: child),
    );
  }
}

/// Two rings of light that spread from the lock once, when it opens.
class _Ripple extends StatelessWidget {
  const _Ripple({required this.play});

  final bool play;

  @override
  Widget build(BuildContext context) {
    if (!play) return const SizedBox.shrink();
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1400),
      builder: (context, t, _) => Stack(
        alignment: Alignment.center,
        children: [
          for (final start in const [0.0, 0.25])
            _ring(((t - start) / (1 - start)).clamp(0.0, 1.0)),
        ],
      ),
    );
  }

  Widget _ring(double t) {
    final eased = Curves.easeOutCubic.transform(t);
    return IgnorePointer(
      child: Transform.scale(
        scale: 1 + eased * 0.7,
        child: Container(
          width: 196,
          height: 196,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: _amber.withValues(alpha: (1 - t) * 0.6),
              width: 2,
            ),
          ),
        ),
      ),
    );
  }
}
