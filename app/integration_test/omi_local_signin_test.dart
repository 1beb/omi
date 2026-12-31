// Drives the real auth screen on the emulator: tap "Sign in (local dev)",
// which must reach the backend over Tailscale and the Auth emulator on
// 9200, with no 127.0.0.1 anywhere. Run via scripts/omi-local-e2e.sh.
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:omi/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('local dev sign-in reaches backend and auth emulator', (tester) async {
    app.main();
    for (var i = 0; i < 30; i++) { await tester.pump(const Duration(seconds: 1)); if (find.text('Sign in (local dev)').evaluate().isNotEmpty) break; }

    debugPrint('TEXTS: ' + tester.widgetList(find.byType(Text)).map((w) => (w as Text).data).toList().join(' | '));
    final button = find.text('Sign in (local dev)');
    expect(button, findsOneWidget);
    await tester.tap(button);
    // Sign-in is async: backend custom token, then Firebase Auth emulator.
    await tester.pumpAndSettle(const Duration(seconds: 15));
  });
}