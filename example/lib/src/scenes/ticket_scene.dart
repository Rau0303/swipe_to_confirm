// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:swipe_to_confirm/swipe_to_confirm.dart';

import '../widgets/action_dock.dart';
import '../widgets/status_line.dart';
import '../widgets/ticket_card.dart';

const _paper = Color(0xFFEEF1F5);
const _ink = Color(0xFF14213D);
const _muted = Color(0xFF6B7488);
const _blue = Color(0xFF2457D6);
const _green = Color(0xFF1E8E5A);
const _red = Color(0xFFC8261A);

/// Cool grey paper, navy ink and a signal blue.
ThemeData ticketTheme() => ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: _blue,
    primary: _blue,
    surface: _paper,
    onSurface: _ink,
  ),
  scaffoldBackgroundColor: _paper,
  navigationBarTheme: NavigationBarThemeData(
    backgroundColor: Colors.white,
    indicatorColor: _blue.withValues(alpha: 0.12),
    elevation: 0,
  ),
);

const _tabular = [FontFeature.tabularFigures()];

/// Paying for a train ticket: the adaptive button with loading, success and
/// a card that can be declined.
class TicketScene extends StatefulWidget {
  const TicketScene({super.key});

  @override
  State<TicketScene> createState() => _TicketSceneState();
}

class _TicketSceneState extends State<TicketScene> {
  final _controller = SwipeToConfirmController();
  bool _declineCard = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pay() async {
    await Future<void>.delayed(const Duration(milliseconds: 1400));
    if (_declineCard) throw StateError('Card declined');
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: SafeArea(
              bottom: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Checkout',
                      style: text.headlineMedium?.copyWith(
                        color: _ink,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ListenableBuilder(
                      listenable: _controller,
                      builder: (context, _) => _Ticket(
                        paid:
                            _controller.status == SwipeToConfirmStatus.success,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _PaymentMethod(
                      decline: _declineCard,
                      onChanged: (value) =>
                          setState(() => _declineCard = value),
                    ),
                  ],
                ),
              ),
            ),
          ),
          ActionDock(
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SwipeToConfirm.adaptive(
                  text: 'Swipe to pay 18\u00a0450\u00a0₸',
                  controller: _controller,
                  onConfirm: _pay,
                  // The status line below shows the error.
                  onError: (error, stackTrace) {},
                  failureDuration: const Duration(milliseconds: 1600),
                ),
                StatusLine(
                  listenable: _controller,
                  builder: (context) => switch (_controller.status) {
                    SwipeToConfirmStatus.success => StatusMessage(
                      icon: Icons.check_circle_rounded,
                      color: _green,
                      text: 'The ticket is in your email.',
                      action: TextButton(
                        onPressed: _controller.reset,
                        child: const Text('Buy again'),
                      ),
                    ),
                    SwipeToConfirmStatus.failure => const StatusMessage(
                      icon: Icons.error_rounded,
                      color: _red,
                      text: 'The bank declined the card.',
                    ),
                    SwipeToConfirmStatus.loading => const StatusMessage(
                      color: _muted,
                      text: 'Waiting for the bank…',
                    ),
                    _ => const StatusMessage(
                      color: _muted,
                      text: 'Seat 14B is held for you for 10 minutes.',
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

class _Ticket extends StatelessWidget {
  const _Ticket({required this.paid});

  final bool paid;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final city = text.headlineSmall?.copyWith(
      color: _ink,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.3,
    );
    final time = text.titleMedium?.copyWith(
      color: _ink,
      fontFeatures: _tabular,
    );
    final small = text.bodySmall?.copyWith(color: _muted);

    final card = TicketCard(
      top: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text('Almaty', style: city)),
              Text('Astana', style: city),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text('08:15', style: time),
              const SizedBox(width: 10),
              const Expanded(child: _Route()),
              const SizedBox(width: 10),
              Text('21:40', style: time),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(child: Text('Fri, 12 January', style: small)),
              Text('13 h 25 min', style: small),
              Expanded(
                child: Text(
                  'Train 712',
                  style: small,
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
        ],
      ),
      bottom: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              Expanded(flex: 3, child: _Field('Passenger', 'Aigerim S.')),
              Expanded(child: _Field('Car', '7')),
              Expanded(child: _Field('Seat', '14B')),
            ],
          ),
          const SizedBox(height: 20),
          const _PriceRow('Ticket', '17 900 ₸'),
          const SizedBox(height: 6),
          const _PriceRow('Service fee', '550 ₸'),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: Color(0xFFE3E7EE)),
          ),
          _PriceRow('Total', '18 450 ₸', style: text.titleMedium),
        ],
      ),
    );

    return Stack(
      children: [
        card,
        // In the empty middle of the price rows, so no amount is covered.
        Positioned(
          left: 0,
          right: 0,
          bottom: 66,
          child: Center(child: _PaidStamp(visible: paid)),
        ),
      ],
    );
  }
}

/// A line from departure to arrival with the train in the middle.
class _Route extends StatelessWidget {
  const _Route();

  @override
  Widget build(BuildContext context) {
    const line = Expanded(
      child: SizedBox(height: 1.5, child: ColoredBox(color: Color(0xFFC3CAD6))),
    );
    Widget dot(Color color) => Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 2),
      ),
    );
    return Row(
      children: [
        dot(_ink),
        line,
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _blue.withValues(alpha: 0.1),
          ),
          child: const Icon(Icons.train_rounded, size: 17, color: _blue),
        ),
        line,
        dot(_blue),
      ],
    );
  }
}

/// A rubber stamp that lands on the ticket when it is paid.
class _PaidStamp extends StatelessWidget {
  const _PaidStamp({required this.visible});

  final bool visible;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: const Duration(milliseconds: 180),
        child: AnimatedScale(
          scale: visible ? 1 : 1.8,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeInCubic,
          child: Transform.rotate(
            angle: -0.22,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                border: Border.all(color: _green, width: 2.5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'PAID',
                style: TextStyle(
                  color: _green,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 4,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: text.bodySmall?.copyWith(color: _muted)),
        const SizedBox(height: 2),
        Text(
          value,
          style: text.titleMedium?.copyWith(
            color: _ink,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow(this.label, this.amount, {this.style});

  final String label;
  final String amount;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final base = (style ?? Theme.of(context).textTheme.bodyLarge)?.copyWith(
      color: style == null ? _muted : _ink,
      fontWeight: style == null ? null : FontWeight.w700,
    );
    return Row(
      children: [
        Expanded(child: Text(label, style: base)),
        Text(
          amount,
          style: base?.copyWith(color: _ink, fontFeatures: _tabular),
        ),
      ],
    );
  }
}

class _PaymentMethod extends StatelessWidget {
  const _PaymentMethod({required this.decline, required this.onChanged});

  final bool decline;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 30,
              decoration: BoxDecoration(
                color: _ink,
                borderRadius: BorderRadius.circular(6),
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.credit_card_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Card ending in 4021',
                    style: text.bodyLarge?.copyWith(
                      color: _ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    decline ? 'The bank will decline it' : 'Has enough money',
                    style: text.bodySmall?.copyWith(color: _muted),
                  ),
                ],
              ),
            ),
            Switch.adaptive(
              value: decline,
              activeTrackColor: const Color(0xFFC8261A),
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }
}
