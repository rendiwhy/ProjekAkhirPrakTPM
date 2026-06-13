import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../core/theme.dart';
import '../controllers/profile_controller.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ProfileController());

    return Obx(() {
      if (controller.isLoading.value) {
        return const Scaffold(
          backgroundColor: AppTheme.vintagePaper,
          body: Center(
            child: CircularProgressIndicator(color: AppTheme.mataramGold),
          ),
        );
      }

      return Scaffold(
        backgroundColor: AppTheme.vintagePaper,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          actions: [
            IconButton(
              icon: const Icon(
                Icons.edit_note_rounded,
                color: AppTheme.colonialRed,
                size: 32,
              ),
              onPressed: controller.showEditProfileDialog,
              tooltip: 'Edit Profil',
            ),
            const SizedBox(width: 10),
          ],
        ),
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              Stack(
                alignment: Alignment.bottomRight,
                children: [
                  Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [AppTheme.mataramGold, AppTheme.colonialRed],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.colonialRed.withOpacity(0.3),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: CircleAvatar(
                      radius: 70,
                      backgroundColor: AppTheme.vintagePaper,
                      backgroundImage: controller.imageFile.value != null
                          ? FileImage(controller.imageFile.value!)
                          : null,
                      child: controller.imageFile.value == null
                          ? const Icon(
                              Icons.account_balance,
                              size: 60,
                              color: AppTheme.darkIron,
                            )
                          : null,
                    ),
                  ),
                  InkWell(
                    onTap: controller.showImagePickerOptions,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.darkIron,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppTheme.vintagePaper,
                          width: 3,
                        ),
                      ),
                      child: const Icon(
                        Icons.camera_alt_rounded,
                        color: AppTheme.mataramGold,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 25),

              Text(
                controller.userData.value?['fullname'] ?? '-',
                textAlign: TextAlign.center,
                style: AppTheme.headlineStyle.copyWith(fontSize: 28),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.darkIron.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppTheme.mataramGold.withOpacity(0.5),
                  ),
                ),
                child: Text(
                  '@${controller.userData.value?['username'] ?? '-'}',
                  style: AppTheme.bodyStyle.copyWith(
                    color: AppTheme.colonialRed,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(height: 40),

              Container(
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: AppTheme.mataramGold, width: 1),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Text(
                        '— Keterangan Sistem —',
                        style: AppTheme.bodyStyle.copyWith(
                          fontStyle: FontStyle.italic,
                          color: AppTheme.mataramGold,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildSystemRow(
                      Icons.vpn_key_rounded,
                      'Sandi Kriptografi',
                      'Terenkripsi (SHA-256)',
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Divider(color: AppTheme.mataramGold, thickness: 0.5),
                    ),
                    _buildSystemRow(
                      Icons.account_tree_rounded,
                      'Pusat Data',
                      'Lokal (SQLite)',
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Divider(color: AppTheme.mataramGold, thickness: 0.5),
                    ),
                    _buildSystemRow(
                      Icons.history_edu,
                      'Edisi Kronik',
                      'KalaJogja v1.0.0',
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.darkIron,
                    foregroundColor: Colors.white,
                    elevation: 5,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: controller.logout,
                  icon: const Icon(
                    Icons.exit_to_app_rounded,
                    color: AppTheme.mataramGold,
                  ),
                  label: Text(
                    'LOGOUT',
                    style: AppTheme.bodyStyle.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildSystemRow(IconData icon, String title, String subtitle) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.colonialRed, size: 26),
        const SizedBox(width: 15),
        Expanded(
          child: Text(
            title,
            style: AppTheme.bodyStyle.copyWith(
              fontSize: 15,
              color: AppTheme.darkIron,
            ),
          ),
        ),
        Text(
          subtitle,
          style: AppTheme.bodyStyle.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: AppTheme.darkIron,
          ),
        ),
      ],
    );
  }
}
