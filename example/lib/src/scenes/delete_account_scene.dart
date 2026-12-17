// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:swipe_to_confirm/swipe_to_confirm.dart';

import '../widgets/action_dock.dart';
import '../widgets/status_line.dart';

const _red = Color(0xFFC8261A);
const _ink = Color(0xFF1D1B1A);
const _muted = Color(0xFF6E6763);
const _line = Color(0xFFEDE8E6);
const _dock = Color(0xFFFAF4F3);

/// White, with a red that is only used for the dangerous action.
ThemeData deleteAccountTheme() => ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: _red,
    primary: _red,
    surface: Colors.white,
    onSurface: _ink,
  ),
  scaffoldBackgroundColor: Colors.white,
  navigationBarTheme: NavigationBarThemeData(
    backgroundColor: _dock,
    indicatorColor: _red.withValues(alpha: 0.1),
    elevation: 0,
  ),
);

const _months = [
  'January', 'February', 'March', 'April', 'May', 'June', 'July', //
  'August', 'September', 'October', 'November', 'December',
];

/// Deleting an account: custom colors, corners and icon, and a threshold
/// close to the end of the track.
class DeleteAccountScene extends StatefulWidget {
  const DeleteAccountScene({super.key});

  @override
  State<DeleteAccountScene> createState() => _DeleteAccountSceneState();
}

class _DeleteAccountSceneState extends State<DeleteAccountScene> {
  final _controller = SwipeToConfirmController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String get _deletionDate {
    final date = DateTime.now().add(const Duration(days: 30));
    return '${date.day} ${_months[date.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: SafeArea(
              bottom: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: ListenableBuilder(
                  listenable: _controller,
                  builder: (context, _) => _Details(
                    deleted: _controller.status == SwipeToConfirmStatus.success,
                  ),
                ),
              ),
            ),
          ),
          ActionDock(
            color: _dock,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SwipeToConfirm(
                  text: 'Swipe to delete account',
                  controller: _controller,
                  height: 60,
                  threshold: 0.95,
                  borderRadius: BorderRadius.circular(14),
                  trackColor: _red.withValues(alpha: 0.08),
                  progressColor: _red.withValues(alpha: 0.16),
                  thumbColor: _red,
                  successColor: _ink,
                  textStyle: const TextStyle(
                    color: _red,
                    fontWeight: FontWeight.w600,
                  ),
                  icon: const Icon(Icons.delete_outline_rounded),
                  onConfirm: () =>
                      Future<void>.delayed(const Duration(milliseconds: 1200)),
                ),
                StatusLine(
                  listenable: _controller,
                  builder: (context) => switch (_controller.status) {
                    SwipeToConfirmStatus.success => StatusMessage(
                      color: _ink,
                      text: 'Deleted on $_deletionDate.',
                      action: TextButton(
                        onPressed: _controller.reset,
                        child: const Text('Keep my account'),
                      ),
                    ),
                    _ => const StatusMessage(
                      color: _muted,
                      text: 'Swipe all the way to the end.',
                    ),
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The profile and everything that goes with it. Fades and gets crossed out
/// once the account is deleted.
class _Details extends StatelessWidget {
  const _Details({required this.deleted});

  final bool deleted;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Delete account',
          style: text.headlineMedium?.copyWith(
            color: _ink,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 24),
        AnimatedOpacity(
          opacity: deleted ? 0.4 : 1,
          duration: const Duration(milliseconds: 400),
          child: const _Profile(),
        ),
        const SizedBox(height: 24),
        Text(
          'Everything below goes with the account. For 30 days you can '
          'still sign in and keep it.',
          style: text.bodyLarge?.copyWith(color: _muted, height: 1.4),
        ),
        const SizedBox(height: 8),
        for (final (index, (icon, label)) in const [
          (Icons.photo_outlined, '84 photos'),
          (Icons.place_outlined, '3 saved addresses'),
          (Icons.receipt_long_outlined, 'Orders since 2021'),
          (Icons.credit_card_outlined, '2 saved cards'),
        ].indexed)
          _Loss(
            icon,
            label,
            struck: deleted,
            // The items are crossed out one after another.
            delay: Duration(milliseconds: 90 * index),
          ),
      ],
    );
  }
}

class _Profile extends StatelessWidget {
  const _Profile();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        const CircleAvatar(
          radius: 26,
          backgroundColor: Color(0xFFF3E1DE),
          child: Text(
            'AS',
            style: TextStyle(color: _red, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Aigerim Seitkali',
                style: text.titleMedium?.copyWith(
                  color: _ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                'aigerim@example.com',
                style: text.bodyMedium?.copyWith(color: _muted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Loss extends StatelessWidget {
  const _Loss(
    this.icon,
    this.label, {
    required this.struck,
    required this.delay,
  });

  final IconData icon;
  final String label;
  final bool struck;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyLarge!;
    final duration = const Duration(milliseconds: 300) + delay;
    // A curve that waits for `delay`, so the items go one by one.
    final curve = Interval(
      delay.inMilliseconds / duration.inMilliseconds,
      1,
      curve: Curves.easeOut,
    );

    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: _line)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: AnimatedOpacity(
          opacity: struck ? 0.45 : 1,
          duration: duration,
          curve: curve,
          child: Row(
            children: [
              Icon(icon, color: _muted, size: 22),
              const SizedBox(width: 14),
              AnimatedDefaultTextStyle(
                duration: duration,
                curve: curve,
                style: style.copyWith(
                  color: _ink,
                  decoration: struck
                      ? TextDecoration.lineThrough
                      : TextDecoration.none,
                  decorationColor: _red,
                  decorationThickness: 2,
                ),
                child: Text(label),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
