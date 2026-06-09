import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:joblink/app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('JobLink app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: JobLinkApp()),
    );
    await tester.pump();

    // Splash screen shows the brand immediately.
    expect(find.text('JobLink'), findsOneWidget);

    // Do not use pumpAndSettle — splash CircularProgressIndicator animates forever.
    // Advance past the 2s splash delay to confirm navigation works.
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();

    // After splash: onboarding (first launch) or login (returning user).
    final reachedNextScreen = find.text('Get Started').evaluate().isNotEmpty ||
        find.text('Login').evaluate().isNotEmpty ||
        find.text('Injira').evaluate().isNotEmpty ||
        find.text('Skip').evaluate().isNotEmpty;
    expect(reachedNextScreen, isTrue);
  });
}
