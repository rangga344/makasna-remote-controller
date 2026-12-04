// App smoke test: pumps the same widget tree main() builds (providers
// included — the login screen reads GatewayProvider in initState), lets
// the splash resolve the empty cached session, and lands on the
// server-setup screen. SharedPreferences is mocked so the test does not
// touch the platform channel. Providers are created with .value and
// disposed explicitly so no periodic polling timer is left pending when
// the test ends.

import 'package:flutter_test/flutter_test.dart';
import 'package:makasna_remote/main.dart';
import 'package:makasna_remote/providers/gateway_provider.dart';
import 'package:makasna_remote/providers/recorder_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final gateway = GatewayProvider();
    final recorder = RecorderProvider();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<GatewayProvider>.value(value: gateway),
          ChangeNotifierProvider<RecorderProvider>.value(value: recorder),
        ],
        child: const MakasnaRemoteApp(),
      ),
    );
    expect(find.byType(MakasnaRemoteApp), findsOneWidget);
    expect(find.text('MAKASNA REMOTE'), findsWidgets);

    // Let the splash session check (450 ms settle + prefs read) finish,
    // then advance through the route transition to the login screen.
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('REMOTE SERVER CONNECTION'), findsOneWidget);
    expect(find.text('CONNECT & OPEN REMOTE CONTROLLER'), findsOneWidget);

    // Cancel the providers' periodic polling timers before the test
    // ends, otherwise flutter_test fails on pending timers.
    gateway.dispose();
    recorder.dispose();
  });
}
