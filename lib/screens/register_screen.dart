import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../core/theme.dart';
import '../controllers/register_controller.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Inisialisasi RegisterController
    final controller = Get.put(RegisterController());

    return Scaffold(
      backgroundColor: AppTheme.primaryBackground,
      appBar: AppBar(
        title: const Text('Daftar Penjelajah', style: TextStyle(color: Colors.white)),
        backgroundColor: AppTheme.mataramGold,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white), // Tombol back jadi putih
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Bergabunglah dalam\nEkspedisi Waktu', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, height: 1.2)),
            const SizedBox(height: 30),
            
            _buildTextField('Nama Lengkap', Icons.person_outline, controller.fullnameController),
            const SizedBox(height: 15),
            _buildTextField('Username', Icons.alternate_email, controller.usernameController),
            const SizedBox(height: 15),
            _buildTextField('Password', Icons.lock_outline, controller.passwordController, isPassword: true),
            const SizedBox(height: 30),
            
            Obx(() => SizedBox(
              width: double.infinity,
              height: 55, // Disamakan ukurannya dengan tombol login
              child: ElevatedButton(
                style: AppTheme.primaryButton,
                onPressed: controller.isLoading.value ? null : controller.register,
                child: controller.isLoading.value 
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('DAFTAR SEKARANG', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(String label, IconData icon, TextEditingController controller, {bool isPassword = false}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5, offset: const Offset(0, 3))
        ],
      ),
      child: TextField(
        controller: controller,
        obscureText: isPassword,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: AppTheme.mataramGold),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
          contentPadding: const EdgeInsets.symmetric(vertical: 15),
        ),
      ),
    );
  }
}