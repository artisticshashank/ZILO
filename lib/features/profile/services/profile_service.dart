import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../config/supabase_config.dart';
import 'dart:io';

final profileServiceProvider = Provider<ProfileService>((ref) {
  return ProfileService(SupabaseConfig.client);
});

// Provider to get current user's profile
final currentUserProfileProvider = FutureProvider<Map<String, dynamic>?>((
  ref,
) async {
  final user = SupabaseConfig.client.auth.currentUser;
  if (user == null) return null;

  final service = ref.read(profileServiceProvider);
  return service.getProfile(user.id);
});

class ProfileService {
  final SupabaseClient _supabase;

  ProfileService(this._supabase);

  Future<Map<String, dynamic>?> getProfile(String userId) async {
    try {
      final response = await _supabase
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();
      return response;
    } catch (e) {
      // Handle error or return null
      return null;
    }
  }

  Future<void> updateProfile({
    required String userId,
    required String username,
    required String bio,
    required String avatarUrl,
  }) async {
    final updates = {
      'id': userId,
      'username': username,
      'bio': bio,
      'avatar_url': avatarUrl,
      'updated_at': DateTime.now().toIso8601String(),
    };

    // Using upsert to handle both insert (first time) and update
    await _supabase.from('profiles').upsert(updates);
  }

  Future<String?> uploadAvatar(String userId, File imageFile) async {
    try {
      final fileExt = imageFile.path.split('.').last;
      final fileName = '$userId-${DateTime.now().toIso8601String()}.$fileExt';
      final filePath = fileName;

      await _supabase.storage.from('avatars').upload(filePath, imageFile);

      final imageUrl = _supabase.storage.from('avatars').getPublicUrl(filePath);
      return imageUrl;
    } catch (e) {
      // If the bucket doesn't exist or permissions are wrong this waits
      // ideally we should handle "bucket not found"
      print('Error uploading avatar: $e');
      return null;
    }
  }
}
