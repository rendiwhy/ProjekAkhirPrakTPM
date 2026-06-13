import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'dart:async';
import '../core/theme.dart';
import '../data/local/sqlite_helper.dart';
import 'home_screen.dart';
import 'login_screen.dart';
import 'package:get/get.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  final LocalAuthentication auth = LocalAuthentication();
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    // Efek animasi Kaja muncul secara halus (Fade In)
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(_animationController);
    _animationController.forward();

    _checkSessionAndBiometric();
  }

  Future<void> _checkSessionAndBiometric() async {
    // Delay estetika agar logo Kaja terlihat
    await Future.delayed(const Duration(seconds: 3));

    // 1. Cek apakah ada session aktif di SQLite
    bool isLoggedIn = await SQLiteHelper.instance.checkSession();

    if (!mounted) return;

    if (isLoggedIn) {
      // 2. Jika ada session, verifikasi dengan perangkat keras
      bool canCheckBiometrics = await auth.canCheckBiometrics;
      bool isDeviceSupported = await auth.isDeviceSupported();

      if (canCheckBiometrics && isDeviceSupported) {
        try {
          bool didAuthenticate = await auth.authenticate(
            localizedReason: 'Pindai sidik jari Anda untuk mengakses KalaJogja',
            biometricOnly: true,
          );

          if (didAuthenticate && mounted) {
            Get.offAll(() => const HomeScreen());
          } else {
            Get.offAll(() => const LoginScreen());
          }
        } catch (e) {
          Get.offAll(() => const LoginScreen());
        }
      } else {
        // Jika HP tidak mendukung biometrik, bypass ke Beranda
        Get.offAll(() => const HomeScreen());
      }
    } else {
      // Jika tidak ada session, lempar ke Halaman Login
      Get.offAll(() => const LoginScreen());
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.darkIron, // Latar belakang gelap nan elegan
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // --- LOGO KAJA ---
              Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors
                      .white, // Latar belakang putih untuk menonjolkan Kaja
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.mataramGold.withOpacity(0.4),
                      blurRadius: 40,
                      spreadRadius: 5,
                    ),
                  ],
                  image: const DecorationImage(
                    image: AssetImage('assets/images/logo_kaja.png'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 35),

              // --- TEKS BRANDING ---
              const Text(
                'KalaJogja',
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.mataramGold,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Mesin Waktu Sedang Beroperasi...',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade400,
                  fontStyle: FontStyle.italic,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
