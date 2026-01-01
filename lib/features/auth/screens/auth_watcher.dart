import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/auth_service.dart';
import 'login_screen.dart';
import '../../home/screens/home_screen.dart';
import '../../profile/screens/profile_setup_screen.dart';
import '../../profile/services/profile_service.dart';

class AuthWatcher extends ConsumerWidget {
  const AuthWatcher({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authStateAsync = ref.watch(authStateProvider);

    return authStateAsync.when(
      data: (authState) {
        final session = authState.session;
        if (session != null) {
          return const _UserInitializer(); // Delegate to a widget that checks profile
        } else {
          return const LoginScreen();
        }
      },
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, stack) =>
          Scaffold(body: Center(child: Text('Error: $error'))),
    );
  }
}

class _UserInitializer extends ConsumerWidget {
  const _UserInitializer();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(currentUserProfileProvider);

    return profileAsync.when(
      data: (profile) {
        if (profile != null) {
          // Profile exists, go to Home
          return const HomeScreen();
        } else {
          // No profile, go to Setup
          return const ProfileSetupScreen();
        }
      },
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator(color: Colors.cyan)),
      ),
      error: (err, stack) =>
          Scaffold(body: Center(child: Text("Error loading profile: $err"))),
    );
  }
}
