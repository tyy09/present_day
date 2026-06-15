import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  // Remplace ces valeurs par celles de ton projet Supabase
  static const String supabaseUrl = 'https://xjypfrzgydanlfpzuidg.supabase.co';

  static const String supabaseAnonKey = 'sb_publishable_TuPdklW6arUTrnyEi-Rs0w_KA-YVwf3';

  static Future<void> initialize() async {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
    );
  }

  static SupabaseClient get client => Supabase.instance.client;
}