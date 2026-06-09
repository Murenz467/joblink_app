import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

/// Enabled when `--dart-define=FIREBASE_ENABLED=true` or options are configured.
bool get isFirebaseConfigured {
  const forced = bool.fromEnvironment('FIREBASE_ENABLED');
  if (forced) return true;
  try {
    final o = DefaultFirebaseOptions.currentPlatform;
    return !o.apiKey.contains('YOUR_API_KEY');
  } catch (_) {
    return false;
  }
}

Future<void> initFirebase() async {
  if (!isFirebaseConfigured) return;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (_) {
    // Firebase not configured yet — app still works without push.
  }
}
