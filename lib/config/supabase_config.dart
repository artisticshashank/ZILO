import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  // TODO: Replace with your actual Supabase URL and Anon Key
  static const String url = 'https://jgesywolqxdewaiufohq.supabase.co';
  static const String anonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImpnZXN5d29scXhkZXdhaXVmb2hxIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjcyNzU2OTYsImV4cCI6MjA4Mjg1MTY5Nn0._RkrHIjWOBwaHAXvpz1NZaOFii1jromnRchMXEnVZsU';

  static Future<void> initialize() async {
    await Supabase.initialize(
      url: url,
      anonKey: anonKey,
    );
  }

  static SupabaseClient get client => Supabase.instance.client;
}
