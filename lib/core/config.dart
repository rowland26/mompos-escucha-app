// configuracion de supabase para llamarla en main.dart
import 'package:supabase_flutter/supabase_flutter.dart';

class AppConfig {
  static const supabaseUrl = 'https://hczitaoqyhzxjsuttwrz.supabase.co';
  static const supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imhjeml0YW9xeWh6eGpzdXR0d3J6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjE1OTcwNjgsImV4cCI6MjA3NzE3MzA2OH0.hOX0QDZuKUBo5I9IuynFOkMvKlvOaSyt1iPCU7dF--k';

  static Future<void> initSupabase() async {
    await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
  }
}
