import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'src/widgets/game_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://lggwfvssqkrqiuvjfqvw.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImxnZ3dmdnNzcWtycWl1dmpmcXZ3Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjIzNjA1MTMsImV4cCI6MjA3NzkzNjUxM30.0pP5MIXNzOixsUWqEjL_hUC6e6UUY51vxX7SPFaDys4',
  );

  runApp(const GameApp());
}
