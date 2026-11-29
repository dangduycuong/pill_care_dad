import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart' as m;
import 'package:flutter_localizations/flutter_localizations.dart' as fl;
import 'package:material_ui/material_ui.dart';

import 'firebase_options.dart';
import 'screens/home_screen.dart';
import 'services/alarm_service.dart';

void main() async {
  m.WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    m.debugPrint('Lỗi Firebase: $e');
  }

  try {
    await AlarmService.init();
  } catch (e) {
    m.debugPrint('Lỗi Alarm: $e');
  }

  m.runApp(const PillCareDadApp());
}

class PillCareDadApp extends m.StatelessWidget {
  const PillCareDadApp({super.key});

  @override
  m.Widget build(m.BuildContext context) {
    return m.MaterialApp(
      title: 'Nhắc Uống Thuốc',
      debugShowCheckedModeBanner: false,
      localizationsDelegates: [
        GlobalMaterialLocalizations.delegate,
        fl.GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [m.Locale('vi', 'VN')],
      locale: const m.Locale('vi', 'VN'),
      theme: m.ThemeData(
        colorScheme: m.ColorScheme.fromSeed(seedColor: m.Colors.teal),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
