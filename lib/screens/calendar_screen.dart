import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/theme.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime? _selectedDate;

  String _hasilWeton = "";
  String _hasilSaka = "";
  String _hasilHijriyah = "";

  @override
  void initState() {
    super.initState();
    // Inisialisasi awal ke waktu saat ini (Masa Kini)
    _selectedDate = DateTime.now();
    _kalkulasiSemuaDimensi();
  }

  void _tampilkanError(String pesan) {
    setState(() {
      _hasilWeton = "-";
      _hasilSaka = "-";
      _hasilHijriyah = "-";
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          pesan,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppTheme.colonialRed,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _kalkulasiSemuaDimensi() {
    if (_selectedDate == null) return;

    // ERROR HANDLING: Batasan data arsip sebelum era Mataram Islam (1613)
    if (_selectedDate!.year < 1613) {
      _tampilkanError(
        'Anomali Waktu! Data kalender sebelum era Mataram Islam (1613) belum tersedia di arsip.',
      );
      return;
    }

    setState(() {
      _hasilWeton = _hitungWeton(_selectedDate!);
      _hasilSaka = _hitungSaka(_selectedDate!);
      _hasilHijriyah = _hitungHijriyah(_selectedDate!);
    });
  }

  // --- 1. ALGORITMA WETON ---
  String _hitungWeton(DateTime date) {
    final List<String> hari = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];
    final List<String> pasaran = ['Legi', 'Pahing', 'Pon', 'Wage', 'Kliwon'];

    String namaHari = hari[date.weekday - 1];

    DateTime epoch = DateTime(1970, 1, 1);
    int selisihHari = date.difference(epoch).inDays;
    int indexPasaran = ((selisihHari + 3) % 5 + 5) % 5;

    return '$namaHari ${pasaran[indexPasaran]}';
  }

  // --- 2. ALGORITMA SAKA ---
  String _hitungSaka(DateTime date) {
    final List<String> sasihNames = [
      'Sasih Kapitu',
      'Sasih Kaulu',
      'Sasih Kasanga',
      'Sasih Kadasa',
      'Sasih Jiyestha',
      'Sasih Sadha',
      'Sasih Kasa',
      'Sasih Karo',
      'Sasih Katiga',
      'Sasih Kapat',
      'Sasih Kalima',
      'Sasih Kanem',
    ];
    final List<String> saptawara = [
      'Redite',
      'Soma',
      'Anggara',
      'Budha',
      'Wraspati',
      'Sukra',
      'Saniscara',
    ];
    final List<String> pancawara = ['Paing', 'Pon', 'Wage', 'Kliwon', 'Umanis'];

    int thnMasehi = date.year;
    int blnMasehi = date.month;
    int tglMasehi = date.day;

    int tahunSaka = (blnMasehi < 3 || (blnMasehi == 3 && tglMasehi < 21))
        ? thnMasehi - 79
        : thnMasehi - 78;

    String sasih = sasihNames[blnMasehi - 1];
    String sapta = saptawara[date.weekday % 7];

    DateTime refDate = DateTime(1970, 1, 1);
    int diffDays = date.difference(refDate).inDays;
    String panca = pancawara[((diffDays + 0) % 5 + 5) % 5];

    return "$sapta $panca, $sasih\nTahun $tahunSaka Saka";
  }

  // --- 3. ALGORITMA HIJRIYAH ---
  String _hitungHijriyah(DateTime date) {
    final List<String> bulanHijriyah = [
      'Muharram',
      'Safar',
      'Rabiul Awal',
      'Rabiul Akhir',
      'Jumadil Awal',
      'Jumadil Akhir',
      'Rajab',
      'Sya\'ban',
      'Ramadhan',
      'Syawal',
      'Dzulqa\'dah',
      'Dzulhijjah',
    ];

    int day = date.day;
    int month = date.month;
    int year = date.year;

    int m = month;
    int y = year;
    if (m < 3) {
      y -= 1;
      m += 12;
    }

    int a = y ~/ 100;
    int b = 2 - a + (a ~/ 4);
    if (y < 1583) b = 0;

    int jd =
        (365.25 * (y + 4716)).floor() +
        (30.6001 * (m + 1)).floor() +
        day +
        b -
        1524;
    jd -= 1948440;

    int z = jd + 10632;
    int n = (z - 1) ~/ 10631;
    z = z - 10631 * n + 354;
    int j =
        ((10985 - z) ~/ 5316) * ((50 * z) ~/ 17719) +
        (z ~/ 5670) * ((43 * z) ~/ 15238);
    z =
        z -
        ((30 - j) ~/ 15) * ((17719 * j) ~/ 50) -
        (j ~/ 16) * ((15238 * j) ~/ 43) +
        29;

    int hijriMonth = (24 * z) ~/ 709;
    int hijriDay = z - (709 * hijriMonth) ~/ 24;
    int hijriYear = 30 * n + j - 30;

    String namaBulan = bulanHijriyah[hijriMonth - 1];
    String era = "H";
    if (hijriYear <= 0) {
      hijriYear = (hijriYear - 1).abs();
      era = "SH (Sebelum Hijriyah)";
    }

    return "$hijriDay $namaBulan $hijriYear $era";
  }

  // --- PEMILIH TANGGAL ---
  Future<void> _bukaKalender() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      // Batas bawah 1613, batas atas dibuka hingga masa depan untuk utilitas (2100)
      firstDate: DateTime(1613, 1, 1),
      lastDate: DateTime(2100, 12, 31),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.mataramGold,
              onPrimary: Colors.white,
              onSurface: AppTheme.darkIron,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _kalkulasiSemuaDimensi();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryBackground,
      appBar: AppBar(
        title: const Text(
          'Penanggalan Nusantara',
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
              'Mesin Konversi Waktu',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Sinkronisasi lintasan waktu antara Kalender Masehi, Hijriyah, Saka, dan Weton.',
              style: TextStyle(color: Colors.grey, height: 1.5),
            ),
            const SizedBox(height: 30),

            // --- PANEL INPUT TANGGAL ---
            InkWell(
              onTap: _bukaKalender,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.colonialRed,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.colonialRed.withOpacity(0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const Text(
                      'WAKTU MASEHI (ERA SEJARAH)',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.edit_calendar_rounded,
                          color: Colors.white,
                          size: 28,
                        ),
                        const SizedBox(width: 15),
                        Text(
                          _selectedDate == null
                              ? '-'
                              : DateFormat(
                                  'dd MMMM yyyy',
                                ).format(_selectedDate!),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Ketuk untuk memutar waktu',
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),
            const Center(
              child: Icon(
                Icons.sync_alt_rounded,
                color: AppTheme.mataramGold,
                size: 35,
              ),
            ),
            const SizedBox(height: 30),

            // --- PANEL HASIL KONVERSI ---
            const Text(
              'Hasil Konversi Dimensi',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),

            _buildResultCard(
              'Weton Jawa',
              _hasilWeton,
              'Sistem hari pasaran leluhur Nusantara.',
              Icons.calendar_month_rounded,
            ),
            _buildResultCard(
              'Kalender Saka',
              _hasilSaka,
              'Sistem penanggalan Hindu-Jawa kuno.',
              Icons.temple_hindu_rounded,
            ),
            _buildResultCard(
              'Kalender Hijriyah',
              _hasilHijriyah,
              'Sistem penanggalan berbasis fase bulan.',
              Icons.mosque_rounded,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard(
    String title,
    String result,
    String description,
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
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppTheme.mataramGold, size: 28),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  result,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                    color: AppTheme.darkIron,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  description,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
