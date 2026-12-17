// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'scenes/delete_account_scene.dart';
import 'scenes/playground_scene.dart';
import 'scenes/smart_lock_scene.dart';
import 'scenes/ticket_scene.dart';

/// Three real situations for a swipe to confirm button, each with its own
/// look, plus a playground with every option.
class DemoApp extends StatefulWidget {
  const DemoApp({super.key});

  @override
  State<DemoApp> createState() => _DemoAppState();
}

class _DemoAppState extends State<DemoApp> {
  // `--dart-define=scene=2` opens the third scene, handy for screenshots.
  int _index = const int.fromEnvironment('scene').clamp(0, 3);

  /// `null` follows the device. `--dart-define=platform=android` (or `ios`)
  /// forces a look, handy for screenshots.
  TargetPlatform? _platform = switch (const String.fromEnvironment(
    'platform',
  )) {
    'android' => TargetPlatform.android,
    'ios' => TargetPlatform.iOS,
    _ => null,
  };

  ThemeData _theme(int index) {
    final theme = switch (index) {
      0 => ticketTheme(),
      1 => deleteAccountTheme(),
      2 => smartLockTheme(),
      _ => playgroundTheme(),
    };
    return theme.copyWith(platform: _platform);
  }

  @override
  Widget build(BuildContext context) {
    // The app theme follows the open scene, so the navigation bar and the
    // status bar change with it.
    return MaterialApp(
      title: 'swipe_to_confirm',
      debugShowCheckedModeBanner: false,
      theme: _theme(_index),
      home: Scaffold(
        body: IndexedStack(
          index: _index,
          children: [
            Theme(data: _theme(0), child: const TicketScene()),
            Theme(data: _theme(1), child: const DeleteAccountScene()),
            Theme(data: _theme(2), child: const SmartLockScene()),
            Theme(
              data: _theme(3),
              child: PlaygroundScene(
                onPlatformChanged: (platform) =>
                    setState(() => _platform = platform),
              ),
            ),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (index) => setState(() => _index = index),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.confirmation_number_outlined),
              selectedIcon: Icon(Icons.confirmation_number),
              label: 'Ticket',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Account',
            ),
            NavigationDestination(
              icon: Icon(Icons.lock_outline),
              selectedIcon: Icon(Icons.lock),
              label: 'Door',
            ),
            NavigationDestination(
              icon: Icon(Icons.tune_outlined),
              selectedIcon: Icon(Icons.tune),
              label: 'Playground',
            ),
          ],
        ),
      ),
    );
  }
}
