import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../app.dart';
import '../../services/cloud_backend.dart';
import '../../services/json_storage.dart';
import '../../viewmodels/profile_viewmodel.dart';
import 'home_dashboard_page.dart';
import 'profile_page.dart';

// Loads the user's cloud data, then shows onboarding or the home page.
class SessionGate extends StatefulWidget {
  final String uid;

  const SessionGate({super.key, required this.uid});

  @override
  State<SessionGate> createState() => _SessionGateState();
}

class _SessionGateState extends State<SessionGate> {
  late Future<void> _loading = _load();

  Future<void> _load() async {
    JsonStorage.backend = await CloudBackend.open(widget.uid);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _loading,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return buildApp(const _Loading());
        }

        if (snapshot.hasError) {
          return buildApp(
            Scaffold(
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Could not load your data.'),
                      Text(
                        '${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: () => setState(() {
                          _loading = _load();
                        }),
                        child: const Text('Retry'),
                      ),
                      TextButton(
                        onPressed: FirebaseAuth.instance.signOut,
                        child: const Text('Log out'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        return AppProviders(
          child: buildApp(
            Consumer<ProfileViewModel>(
              builder: (context, viewModel, _) {
                if (!viewModel.isLoaded) return const _Loading();
                return viewModel.profile == null
                    ? const ProfilePage(onboarding: true)
                    : const HomeDashboardPage();
              },
            ),
          ),
        );
      },
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}
