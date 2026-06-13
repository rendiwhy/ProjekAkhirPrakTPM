import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import '../data/local/sqlite_helper.dart';
import '../screens/login_screen.dart';
import '../core/theme.dart';

class ProfileController extends GetxController {
  final Rx<Map<String, dynamic>?> userData = Rx<Map<String, dynamic>?>(null);
  final Rx<File?> imageFile = Rx<File?>(null);
  final RxBool isLoading = true.obs;
  final RxBool isSaving = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadUserData();
  }

  Future<void> loadUserData() async {
    final user = await SQLiteHelper.instance.getActiveUser();
    if (user != null) {
      userData.value = user;
      if (user['profile_image'] != null &&
          user['profile_image'].toString().isNotEmpty) {
        imageFile.value = File(user['profile_image']);
      }
      isLoading.value = false;
    }
  }

  Future<void> pickImage(ImageSource source) async {
    final ImagePicker picker = ImagePicker();
    final XFile? pickedFile = await picker.pickImage(
      source: source,
      imageQuality: 80,
    );

    if (pickedFile != null && userData.value != null) {
      final appDir = await getApplicationDocumentsDirectory();
      final fileName = path.basename(pickedFile.path);
      final savedImage = await File(
        pickedFile.path,
      ).copy('${appDir.path}/$fileName');

      await SQLiteHelper.instance.updateProfileImage(
        userData.value!['id'],
        savedImage.path,
      );

      imageFile.value = savedImage;

      Get.snackbar(
        'Berhasil',
        'Potret arsip berhasil diperbarui!',
        backgroundColor: AppTheme.mataramGold,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(15),
      );
    }
  }

  void showImagePickerOptions() {
    Get.bottomSheet(
      SafeArea(
        child: Wrap(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Center(
                child: Container(
                  width: 40,
                  height: 5,
                  decoration: BoxDecoration(
                    color: AppTheme.mataramGold.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(
                Icons.camera_alt_rounded,
                color: AppTheme.colonialRed,
                size: 28,
              ),
              title: const Text(
                'Ambil Potret Langsung (Kamera)',
                style: TextStyle(
                  color: AppTheme.darkIron,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onTap: () {
                Get.back();
                pickImage(ImageSource.camera);
              },
            ),
            const Divider(color: AppTheme.mataramGold, height: 1),
            ListTile(
              leading: const Icon(
                Icons.photo_library_rounded,
                color: AppTheme.mataramGold,
                size: 28,
              ),
              title: const Text(
                'Pilih dari Arsip (Galeri)',
                style: TextStyle(
                  color: AppTheme.darkIron,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onTap: () {
                Get.back();
                pickImage(ImageSource.gallery);
              },
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
      backgroundColor: AppTheme.vintagePaper,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    );
  }

  void showEditProfileDialog() {
    final nameController = TextEditingController(text: userData.value?['fullname']);
    final userController = TextEditingController(text: userData.value?['username']);
    final passController = TextEditingController();
    isSaving.value = false;

    Get.dialog(
      Obx(() => AlertDialog(
        backgroundColor: AppTheme.vintagePaper,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
          side: const BorderSide(color: AppTheme.mataramGold, width: 2),
        ),
        title: Text(
          'Revisi Arsip Identitas',
          style: AppTheme.headlineStyle.copyWith(fontSize: 20),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                style: AppTheme.bodyStyle,
                decoration: const InputDecoration(
                  labelText: 'Nama Lengkap',
                  labelStyle: TextStyle(color: AppTheme.darkIron),
                  prefixIcon: Icon(
                    Icons.history_edu,
                    color: AppTheme.colonialRed,
                  ),
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: AppTheme.colonialRed),
                  ),
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: userController,
                style: AppTheme.bodyStyle,
                decoration: const InputDecoration(
                  labelText: 'Username',
                  labelStyle: TextStyle(color: AppTheme.darkIron),
                  prefixIcon: Icon(
                    Icons.person_search,
                    color: AppTheme.colonialRed,
                  ),
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: AppTheme.colonialRed),
                  ),
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: passController,
                obscureText: true,
                style: AppTheme.bodyStyle,
                decoration: const InputDecoration(
                  labelText: 'Sandi Baru (Opsional)',
                  hintText: 'Biarkan kosong jika tetap',
                  hintStyle: TextStyle(fontSize: 12),
                  labelStyle: TextStyle(color: AppTheme.darkIron),
                  prefixIcon: Icon(
                    Icons.lock_reset,
                    color: AppTheme.colonialRed,
                  ),
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: AppTheme.colonialRed),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: isSaving.value ? null : () => Get.back(),
            child: const Text(
              'Batal',
              style: TextStyle(
                color: Colors.grey,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ElevatedButton(
            style: AppTheme.primaryButton,
            onPressed: isSaving.value
                ? null
                : () async {
                    if (nameController.text.isEmpty || userController.text.isEmpty) {
                      Get.snackbar(
                        'Peringatan',
                        'Nama dan Username wajib diisi!',
                        backgroundColor: AppTheme.colonialRed,
                        colorText: Colors.white,
                        snackPosition: SnackPosition.BOTTOM,
                        margin: const EdgeInsets.all(15),
                      );
                      return;
                    }

                    isSaving.value = true;

                    final result = await SQLiteHelper.instance.updateUserData(
                      userData.value!['id'],
                      nameController.text.trim(),
                      userController.text.trim(),
                      passController.text.trim(),
                    );

                    isSaving.value = false;

                    if (result == 'success') {
                      Get.back();
                      loadUserData();
                      Get.snackbar(
                        'Berhasil',
                        'Identitas berhasil direvisi.',
                        backgroundColor: AppTheme.mataramGold,
                        colorText: Colors.white,
                        snackPosition: SnackPosition.BOTTOM,
                        margin: const EdgeInsets.all(15),
                      );
                    } else {
                      Get.snackbar(
                        'Gagal',
                        result,
                        backgroundColor: AppTheme.colonialRed,
                        colorText: Colors.white,
                        snackPosition: SnackPosition.BOTTOM,
                        margin: const EdgeInsets.all(15),
                      );
                    }
                  },
            child: isSaving.value
                ? const SizedBox(
                    width: 15,
                    height: 15,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Text('Simpan'),
          ),
        ],
      )),
      barrierDismissible: false,
    );
  }

  Future<void> logout() async {
    await SQLiteHelper.instance.logout();
    Get.offAll(() => const LoginScreen());
  }
}
