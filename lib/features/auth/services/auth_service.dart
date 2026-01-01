import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../config/supabase_config.dart';

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(SupabaseConfig.client);
});

final authStateProvider = StreamProvider<AuthState>((ref) {
  return SupabaseConfig.client.auth.onAuthStateChange;
});

class AuthService {
  final SupabaseClient _supabase;

  AuthService(this._supabase);

  User? get currentUser => _supabase.auth.currentUser;

  Stream<AuthState> get authStateChanges => _supabase.auth.onAuthStateChange;

  Future<AuthResponse> signInWithGoogle() async {
    // Google Sign In implementation
    // For Web, Supabase handles specific flows, but for native mobile:

    // Note: You need to configure Google Cloud Platform and get Client IDs
    // and put them in the GoogleSignIn constructor or platform config.
    // Assuming standard web/mobile flow for now.

    // NATIVE FLOW (Android/iOS)
    // You must paste your Web Client ID here for Supabase to verify the login
    const webClientId = '1078705634190-rj2f4tps2uma6cc6ahvjc7ts59kt70b7.apps.googleusercontent.com';
    // const iosClientId = 'YOUR_IOS_CLIENT_ID'; // user might need this for iOS

    final GoogleSignIn googleSignIn = GoogleSignIn(
      serverClientId: webClientId,
      // clientId: iosClientId,
    );

    final googleUser = await googleSignIn.signIn();
    final googleAuth = await googleUser?.authentication;
    final accessToken = googleAuth?.accessToken;
    final idToken = googleAuth?.idToken;

    if (accessToken == null) {
      throw 'No Access Token found.';
    }
    if (idToken == null) {
      throw 'No ID Token found.';
    }

    return _supabase.auth.signInWithIdToken(
      provider: OAuthProvider.google,
      idToken: idToken,
      accessToken: accessToken,
    );
  }

  Future<void> signOut() async {
    await _supabase.auth.signOut();
    final googleSignIn = GoogleSignIn();
    await googleSignIn.signOut();
  }
}
