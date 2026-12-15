import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app.dart';
import 'providers/archive_provider.dart';
import 'providers/settings_provider.dart';

const supabaseUrl = 'https://puihciztrauhbdmalvlb.supabase.co';
const supabasePublishableKey =
    'sb_publishable_Zn0pstcC3lQu4FgcF48UoQ_toKjQ2HQ';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);
  await Supabase.initialize(
    url: supabaseUrl,
    publishableKey: supabasePublishableKey,
  );
  final settings = SettingsProvider();
  await settings.load();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider(create: (_) => ArchiveProvider()),
      ],
      child: const SmoothCamArchiveApp(),
    ),
  );
}
