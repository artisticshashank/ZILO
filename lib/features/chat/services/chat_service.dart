import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../config/supabase_config.dart';

final chatServiceProvider = Provider<ChatService>((ref) {
  return ChatService(SupabaseConfig.client);
});

// Stream of messages for a specific chat
final chatMessagesProvider =
    StreamProvider.family<List<Map<String, dynamic>>, String>((
      ref,
      receiverId,
    ) {
      final service = ref.watch(chatServiceProvider);
      return service.getMessagesStream(receiverId);
    });

class ChatService {
  final SupabaseClient _supabase;

  ChatService(this._supabase);

  // Send a message
  Future<void> sendMessage(String receiverId, String content) async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    await _supabase.from('messages').insert({
      'sender_id': user.id,
      'receiver_id': receiverId,
      'content': content,
    });
  }

  // Get stream of messages
  Stream<List<Map<String, dynamic>>> getMessagesStream(String receiverId) {
    final user = _supabase.auth.currentUser;
    if (user == null) return const Stream.empty();

    // StreamQuery is not directly supported for complex OR conditions in one go easily with order in some versions,
    // but newer Supabase Flutter SDK supports simple streams.
    // However, for "sender OR receiver" logic combined with realtime, it's safer to use .stream() on the table
    // with a filter, OR just listen to everything and filter client side if the volume is low (QuickChat).
    // Better approach: Use Postgres Function or simple client-side filter on a channel if possible.
    // Standard approach: .stream() with primary keys is best, but we want a query.

    // We will use the standard `.stream()` sorted by inserted_at and filter client side or basic filter.
    // Since .stream() takes Primary Keys or just general list, let's try the general list approach.

    return _supabase
        .from('messages')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .map(
          (maps) => maps.where((msg) {
            final sender = msg['sender_id'];
            final receiver = msg['receiver_id'];
            return (sender == user.id && receiver == receiverId) ||
                (sender == receiverId && receiver == user.id);
          }).toList(),
        );
  }
}
