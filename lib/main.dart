import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showcaseview/showcaseview.dart';
import 'screens/splash_screen.dart';
import 'core/theme.dart';
import 'services/notification_service.dart'; // TAMBAHAN: Import servis notifikasi

void main() async {
  // Memastikan binding Flutter siap sebelum menginisialisasi plugin lokal
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService().init();

  runApp(const KalaJogjaApp());
}

class KalaJogjaApp extends StatelessWidget {
  const KalaJogjaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ShowCaseWidget(
      enableAutoScroll: true,
      builder: (context) => GetMaterialApp(
        title: 'KalaJogja',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primaryColor: AppTheme.mataramGold,
          useMaterial3: true,
        ),
        home: const SplashScreen(),
      ),
    );
  }
}
