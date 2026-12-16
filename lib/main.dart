import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'firebase_options.dart';
import 'views/pages/auth_page.dart';
import 'views/pages/session_gate.dart';
import 'app.dart';

// Optional fixed App Check debug token, see api_keys.json.
const _debugToken = String.fromEnvironment('APPCHECK_DEBUG_TOKEN');
const _useAppCheck = false;
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Firebase AI Logic is protected by App Check. Debug builds use the debug
  // provider; a released web app would need reCAPTCHA here.
  if (_useAppCheck && kDebugMode) {
    final token = _debugToken.isEmpty ? null : _debugToken;
    await FirebaseAppCheck.instance.activate(
      providerWeb: WebDebugProvider(debugToken: token),
      providerAndroid: AndroidDebugProvider(debugToken: token),
    );
  }

  runApp(const NourishRepApp());
}

class NourishRepApp extends StatelessWidget {
  const NourishRepApp({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return buildApp(
            const Scaffold(body: Center(child: CircularProgressIndicator())),
          );
        }

        final user = snapshot.data;
        if (user == null) return buildApp(const AuthPage());

        return SessionGate(key: ValueKey(user.uid), uid: user.uid);
      },
    );
  }
}
