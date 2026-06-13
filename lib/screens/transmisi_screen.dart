import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../core/theme.dart';
import '../controllers/transmisi_controller.dart';

class TransmisiScreen extends StatelessWidget {
  const TransmisiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(TransmisiController());

    return Scaffold(
      backgroundColor: AppTheme.vintagePaper,
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Icon(
              Icons.approval_rounded,
              size: 60,
              color: AppTheme.colonialRed,
            ),
            const SizedBox(height: 15),
            Text(
              'Prasasti Evaluasi\nMatkul TPM',
              textAlign: TextAlign.center,
              style: AppTheme.headlineStyle.copyWith(
                fontSize: 26,
                color: AppTheme.colonialRed,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'Ditenagai oleh Komando Mata Kuliah Teknologi & Pemrograman Mobile (TPM)',
              textAlign: TextAlign.center,
              style: AppTheme.bodyStyle.copyWith(
                fontSize: 11,
                color: Colors.grey.shade600,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 15),
            Text(
              'Tuliskan goresan tinta berisi kesan, pesan, atau masukan untuk evolusi KalaJogja di masa mendatang.',
              textAlign: TextAlign.center,
              style: AppTheme.bodyStyle.copyWith(
                color: AppTheme.darkIron,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 35),

            Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.7),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppTheme.mataramGold, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: TextField(
                controller: controller.kesanController,
                maxLines: 5,
                style: AppTheme.bodyStyle.copyWith(
                  color: AppTheme.darkIron,
                  fontWeight: FontWeight.bold,
                ),
                decoration: InputDecoration(
                  hintText: 'Mulai menulis evaluasi untuk TPM...',
                  hintStyle: AppTheme.bodyStyle.copyWith(
                    color: Colors.grey.shade400,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.all(20),
                ),
              ),
            ),
            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.darkIron,
                  foregroundColor: AppTheme.mataramGold,
                  elevation: 5,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: controller.kirimTransmisi,
                icon: const Icon(Icons.send_rounded),
                label: Text(
                  'KIRIM GULUNGAN PESAN',
                  style: AppTheme.bodyStyle.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                    color: AppTheme.mataramGold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 40),

            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '— Gulungan Terdahulu',
                style: AppTheme.bodyStyle.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.colonialRed,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
            const SizedBox(height: 15),

            Obx(() {
              if (controller.isLoading.value) {
                return const Center(
                  child: CircularProgressIndicator(color: AppTheme.colonialRed),
                );
              } else if (controller.pesanList.isEmpty) {
                return const Text(
                  'Belum ada gulungan pesan yang ditemukan.',
                  style: TextStyle(color: Colors.grey),
                );
              } else {
                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: controller.pesanList.length,
                  itemBuilder: (context, index) {
                    final pesan = controller.pesanList[index];
                    return _buildPesanCard(
                      pesan['id'],
                      pesan['pengirim'],
                      pesan['pesan'],
                      pesan['waktu'],
                      controller,
                    );
                  },
                );
              }
            }),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildPesanCard(int id, String pengirim, String pesan, String era, TransmisiController controller) {
    bool isMilikSaya = pengirim == controller.activeUserName.value;

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.only(left: 20, right: 10, top: 15, bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.8),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
          topRight: Radius.circular(5),
          bottomLeft: Radius.circular(5),
        ),
        border: Border.all(color: AppTheme.mataramGold.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  pengirim,
                  style: AppTheme.headlineStyle.copyWith(
                    fontSize: 16,
                    color: AppTheme.colonialRed,
                  ),
                ),
              ),
              Text(
                era,
                style: AppTheme.bodyStyle.copyWith(
                  fontSize: 11,
                  fontStyle: FontStyle.italic,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(width: 5),

              if (isMilikSaya)
                SizedBox(
                  width: 30,
                  height: 30,
                  child: PopupMenuButton<String>(
                    padding: EdgeInsets.zero,
                    icon: const Icon(
                      Icons.more_vert,
                      color: Colors.grey,
                      size: 20,
                    ),
                    onSelected: (value) {
                      if (value == 'edit') {
                        controller.tampilkanDialogEdit(id, pesan);
                      } else if (value == 'delete') {
                        controller.konfirmasiHapus(id);
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(
                              Icons.edit,
                              size: 18,
                              color: AppTheme.mataramGold,
                            ),
                            SizedBox(width: 8),
                            Text('Edit', style: TextStyle(fontSize: 14)),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, size: 18, color: Colors.red),
                            SizedBox(width: 8),
                            Text(
                              'Hapus',
                              style: TextStyle(fontSize: 14, color: Colors.red),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.only(top: 0, bottom: 8, right: 10),
            child: Divider(color: AppTheme.mataramGold, thickness: 0.5),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Text(
              '"$pesan"',
              style: AppTheme.bodyStyle.copyWith(
                fontSize: 14,
                height: 1.5,
                color: AppTheme.darkIron,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
