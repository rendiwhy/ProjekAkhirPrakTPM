import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../data/local/sqlite_helper.dart';
import '../core/theme.dart';

class RegisterController extends GetxController {
  final fullnameController = TextEditingController();
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  
  final RxBool isLoading = false.obs;

  @override
  void onClose() {
    fullnameController.dispose();
    usernameController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  Future<void> register() async {
    // Validasi input kosong
    if (fullnameController.text.isEmpty || usernameController.text.isEmpty || passwordController.text.isEmpty) {
      Get.snackbar(
        'Peringatan',
        'Semua kolom harus diisi!',
        backgroundColor: AppTheme.colonialRed,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(15),
      );
      return;
    }

    isLoading.value = true;
    
    // REVISI: Mengirim 3 parameter saja (tanpa NIM)
    bool success = await SQLiteHelper.instance.registerUser(
      usernameController.text,
      passwordController.text,
      fullnameController.text,
    );

    isLoading.value = false;

    if (success) {
      Get.back(); // Kembali ke halaman login seketika
      Get.snackbar(
        'Berhasil',
        'Registrasi Berhasil! Silakan Login.',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(15),
      );
    } else {
      Get.snackbar(
        'Gagal',
        'Registrasi Gagal. Username mungkin sudah terpakai.',
        backgroundColor: AppTheme.colonialRed,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(15),
      );
    }
  }
}
