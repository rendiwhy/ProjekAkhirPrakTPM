import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:local_auth/local_auth.dart';
import '../data/local/sqlite_helper.dart';
import '../screens/home_screen.dart';
import '../core/theme.dart';

class LoginController extends GetxController {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  
  // State management dengan GetX
  final RxBool isLoading = false.obs;

  @override
  void onClose() {
    usernameController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  // =======================================================
  // FUNGSI 1: LOGIN MANUAL (SANDI)
  // =======================================================
  Future<void> login() async {
    isLoading.value = true;

    final user = await SQLiteHelper.instance.loginUser(
      usernameController.text,
      passwordController.text,
    );

    isLoading.value = false;

    if (user != null) {
      Get.offAll(() => const HomeScreen());
    } else {
      Get.snackbar(
        'Akses Ditolak',
        'Kredensial tidak valid!',
        backgroundColor: AppTheme.colonialRed,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(15),
      );
    }
  }

  // =======================================================
  // FUNGSI 2: LOGIN BIOMETRIK (CAP JEMPOL)
  // =======================================================
  Future<void> loginWithBiometrics() async {
    final LocalAuthentication auth = LocalAuthentication();
    try {
      final bool canAuthenticateWithBiometrics = await auth.canCheckBiometrics;
      final bool canAuthenticate =
          canAuthenticateWithBiometrics || await auth.isDeviceSupported();

      if (!canAuthenticate) {
        Get.snackbar(
          'Tidak Mendukung',
          'Perangkat tidak mendukung sensor sidik jari.',
          backgroundColor: AppTheme.colonialRed,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(15),
        );
        return;
      }

      // Cek apakah ada riwayat akun di tabel session (id = 1)
      final db = await SQLiteHelper.instance.database;
      final sessionCheck = await db.query('session', where: 'id = 1');

      if (sessionCheck.isEmpty || sessionCheck.first['user_id'] == null) {
        Get.snackbar(
          'Gagal Mengakses',
          'Belum ada jejak identitas. Silakan masuk dengan sandi terlebih dahulu.',
          backgroundColor: AppTheme.colonialRed,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(15),
        );
        return;
      }

      // Memanggil Dialog Sensor Sidik Jari Asli Bawaan Android
      final bool didAuthenticate = await auth.authenticate(
        localizedReason: 'Silakan otentikasi untuk masuk',
      );

      if (didAuthenticate) {
        // Jika cap jempol valid, buka paksa sesi yang tersimpan
        await db.rawUpdate('UPDATE session SET is_logged_in = 1 WHERE id = 1');
        Get.offAll(() => const HomeScreen());
      }
    } catch (e) {
      debugPrint(e.toString());
    }
  }
}
