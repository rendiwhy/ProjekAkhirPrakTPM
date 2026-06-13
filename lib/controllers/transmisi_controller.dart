import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../data/local/sqlite_helper.dart';
import '../core/theme.dart';

class TransmisiController extends GetxController {
  final kesanController = TextEditingController();

  final RxList<Map<String, dynamic>> pesanList = <Map<String, dynamic>>[].obs;
  final RxString activeUserName = "Pengembara Anonim".obs;
  final RxBool isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    loadData();
  }

  @override
  void onClose() {
    kesanController.dispose();
    super.onClose();
  }

  Future<void> loadData() async {
    final user = await SQLiteHelper.instance.getActiveUser();
    if (user != null) {
      activeUserName.value = user['fullname'];
    }

    final data = await SQLiteHelper.instance.getTransmisi();

    if (data.isEmpty) {
      await SQLiteHelper.instance.insertTransmisi(
        'Trenggana',
        'Kesan TPM: Pembuatan KalaJogja melatih logika software engineering secara nyata. Materi LBS dan SQLite sangat bermanfaat untuk membangun fitur mesin waktu ini.',
        'Data Awal',
      );
      await SQLiteHelper.instance.insertTransmisi(
        'Penjelajah Waktu',
        'Pesan TPM: Semoga kurikulum ke depannya terus mempertahankan standar project-based learning seperti ini agar mahasiswa siap menghadapi tantangan industri.',
        'Data Awal',
      );
      loadData();
      return;
    }

    pesanList.value = data;
    isLoading.value = false;
  }

  Future<void> kirimTransmisi() async {
    if (kesanController.text.trim().isEmpty) return;

    FocusManager.instance.primaryFocus?.unfocus();
    
    final String waktuSekarang = DateFormat(
      'dd MMM yyyy, HH:mm',
    ).format(DateTime.now());

    await SQLiteHelper.instance.insertTransmisi(
      activeUserName.value,
      kesanController.text.trim(),
      waktuSekarang,
    );

    Get.snackbar(
      'Berhasil',
      'Gulungan pesan evaluasi berhasil dikirim!',
      backgroundColor: AppTheme.mataramGold,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(15),
    );

    kesanController.clear();
    isLoading.value = true;
    loadData();
  }

  void tampilkanDialogEdit(int id, String pesanLama) {
    final editController = TextEditingController(text: pesanLama);

    Get.dialog(
      AlertDialog(
        backgroundColor: AppTheme.vintagePaper,
        title: const Text(
          'Edit Gulungan Pesan',
          style: TextStyle(
            color: AppTheme.colonialRed,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: TextField(
          controller: editController,
          maxLines: 4,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: AppTheme.mataramGold),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.mataramGold,
            ),
            onPressed: () async {
              if (editController.text.trim().isNotEmpty) {
                final String waktuBaru =
                    DateFormat('dd MMM yyyy, HH:mm').format(DateTime.now()) +
                    ' (Diedit)';
                await SQLiteHelper.instance.updateTransmisi(
                  id,
                  editController.text.trim(),
                  waktuBaru,
                );

                Get.back();
                Get.snackbar(
                  'Berhasil',
                  'Pesan berhasil diperbarui!',
                  backgroundColor: Colors.green,
                  colorText: Colors.white,
                  snackPosition: SnackPosition.BOTTOM,
                  margin: const EdgeInsets.all(15),
                );
                isLoading.value = true;
                loadData();
              }
            },
            child: const Text(
              'Simpan Perubahan',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void konfirmasiHapus(int id) {
    Get.dialog(
      AlertDialog(
        backgroundColor: AppTheme.vintagePaper,
        title: const Text(
          'Hapus Prasasti?',
          style: TextStyle(
            color: AppTheme.colonialRed,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: const Text(
          'Pesan yang dihapus akan musnah dari catatan waktu secara permanen.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.colonialRed,
            ),
            onPressed: () async {
              await SQLiteHelper.instance.deleteTransmisi(id);
              Get.back();
              Get.snackbar(
                'Terhapus',
                'Pesan berhasil dihapus!',
                backgroundColor: AppTheme.colonialRed,
                colorText: Colors.white,
                snackPosition: SnackPosition.BOTTOM,
                margin: const EdgeInsets.all(15),
              );
              isLoading.value = true;
              loadData();
            },
            child: const Text(
              'Ya, Hapus',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
