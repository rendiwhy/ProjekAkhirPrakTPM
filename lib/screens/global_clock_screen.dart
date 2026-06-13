import 'dart:async';
import 'package:flutter/material.dart';
import '../core/theme.dart';

class GlobalClockScreen extends StatefulWidget {
  const GlobalClockScreen({super.key});

  @override
  State<GlobalClockScreen> createState() => _GlobalClockScreenState();
}

class _GlobalClockScreenState extends State<GlobalClockScreen> {
  late Timer _timer;
  DateTime _currentUtcTime = DateTime.now().toUtc();

  @override
  void initState() {
    super.initState();
    // Memperbarui waktu setiap detik agar jam terus berdetak
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _currentUtcTime = DateTime.now().toUtc();
        });
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel(); // Wajib dimatikan agar tidak memory leak
    super.dispose();
  }

  // Fungsi untuk mendapatkan waktu berdasarkan offset zona waktu
  String _getFormattedTime(int offsetHours) {
    DateTime localTime = _currentUtcTime.add(Duration(hours: offsetHours));
    String hour = localTime.hour.toString().padLeft(2, '0');
    String minute = localTime.minute.toString().padLeft(2, '0');
    String second = localTime.second.toString().padLeft(2, '0');
    return '$hour:$minute:$second';
  }

  String _getDate(int offsetHours) {
    DateTime localTime = _currentUtcTime.add(Duration(hours: offsetHours));
    List<String> months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Ags',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return '${localTime.day} ${months[localTime.month - 1]} ${localTime.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryBackground,
      appBar: AppBar(
        title: const Text(
          'Sinkronisasi Waktu Global',
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
        backgroundColor: AppTheme.mataramGold,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Jaringan Komunikasi Lintas Era',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Pantau perbedaan zona waktu dari berbagai pusat komando militer dan rute logistik masa lampau secara real-time.',
              style: TextStyle(color: Colors.grey, height: 1.5),
            ),
            const SizedBox(height: 30),

            // Kategori 1: Imperium Asing
            const Text(
              'Pusat Komando Kolonial',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.colonialRed,
              ),
            ),
            const Divider(),
            _buildClockCard(
              'London, Inggris',
              'Invasi & Geger Sepehi',
              0,
              Icons.account_balance,
            ), // UTC +0
            _buildClockCard(
              'Amsterdam, Belanda',
              'Pemerintahan VOC',
              1,
              Icons.gavel,
            ), // UTC +1
            _buildClockCard(
              'Tokyo, Jepang',
              'Markas Militer Asia',
              9,
              Icons.military_tech,
            ), // UTC +9

            const SizedBox(height: 25),

            // Kategori 2: Rute Nusantara
            const Text(
              'Rute Logistik & Pertahanan',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.mataramGold,
              ),
            ),
            const Divider(),
            _buildClockCard(
              'WIB (Jawa)',
              'Pusat Mataram & Batavia',
              7,
              Icons.map,
            ), // UTC +7
            _buildClockCard(
              'WITA (Celebes)',
              'Transit Jalur Rempah',
              8,
              Icons.sailing,
            ), // UTC +8
            _buildClockCard(
              'WIT (Maluku)',
              'Pusat Rempah Utama',
              9,
              Icons.spa,
            ), // UTC +9
          ],
        ),
      ),
    );
  }

  Widget _buildClockCard(
    String location,
    String description,
    int offsetHours,
    IconData icon,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.mataramGold.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppTheme.mataramGold, size: 28),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  location,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _getFormattedTime(offsetHours),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'monospace',
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _getDate(offsetHours),
                style: const TextStyle(
                  color: AppTheme.mataramGold,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
