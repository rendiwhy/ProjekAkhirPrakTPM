import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';
import '../core/theme.dart';

class CurrencyScreen extends StatefulWidget {
  const CurrencyScreen({super.key});

  @override
  State<CurrencyScreen> createState() => _CurrencyScreenState();
}

class _CurrencyScreenState extends State<CurrencyScreen> {
  bool _isLoading = true;
  Map<String, dynamic> _rates = {};
  String _lastUpdate = '';

  // Controller & State untuk Fitur 1: Historis Gulden
  final TextEditingController _guldenController = TextEditingController();
  double _resultEuro = 0.0;
  double _resultRupiahFromGulden = 0.0;

  // Controller & State untuk Fitur 2: Konversi Modern Dua Arah
  final TextEditingController _modernController = TextEditingController();
  String _fromCurrency = 'EUR';
  String _toCurrency = 'IDR';
  double _modernResult = 0.0;

  final List<String> _supportedCurrencies = ['IDR', 'EUR', 'GBP', 'JPY'];

  // Kamus label mata uang sejarah
  final Map<String, String> _currencyLabels = {
    'IDR': 'Rupiah (Nusantara)',
    'EUR': 'Euro (Pewaris Gulden)',
    'GBP': 'Pound (Era Raffles)',
    'JPY': 'Yen (Era Pendudukan)',
  };

  @override
  void initState() {
    super.initState();
    _fetchRates();
  }

  Future<void> _fetchRates() async {
    try {
      // Mengambil base EUR agar mudah mengkalkulasi Gulden
      final response = await http.get(
        Uri.parse('https://open.er-api.com/v6/latest/EUR'),
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (mounted) {
          setState(() {
            _rates = data['rates'];
            _rates['EUR'] = 1.0; // Memastikan EUR ada di dalam map rates
            _lastUpdate = DateFormat(
              'dd MMM yyyy, HH:mm',
            ).format(DateTime.now());
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          // Fallback Data jika Offline
          _rates = {'IDR': 17500.0, 'EUR': 1.0, 'GBP': 0.85, 'JPY': 160.0};
          _lastUpdate = 'Mode Luring (Offline)';
          _isLoading = false;
        });
      }
    }
  }

  // LOGIKA 1: Kalkulasi Gulden
  void _calculateGulden(String value) {
    if (value.isEmpty) {
      setState(() {
        _resultEuro = 0.0;
        _resultRupiahFromGulden = 0.0;
      });
      return;
    }
    double gulden = double.tryParse(value) ?? 0.0;
    setState(() {
      // 1 Euro = 2.20371 Gulden
      _resultEuro = gulden / 2.20371;
      _resultRupiahFromGulden = _resultEuro * (_rates['IDR'] ?? 17500.0);
    });
  }

  // LOGIKA 2: Kalkulasi Modern Dua Arah
  void _calculateModern() {
    String value = _modernController.text;
    if (value.isEmpty || _rates.isEmpty) {
      setState(() => _modernResult = 0.0);
      return;
    }

    double input = double.tryParse(value) ?? 0.0;
    double rateFrom = _rates[_fromCurrency] ?? 1.0;
    double rateTo = _rates[_toCurrency] ?? 1.0;

    setState(() {
      // Konversi ke Base (EUR) dulu, lalu kalikan dengan Target
      double baseValue = input / rateFrom;
      _modernResult = baseValue * rateTo;
    });
  }

  String _formatCurrency(double amount, String currencyCode) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: '$currencyCode ',
      decimalDigits: 2,
    ).format(amount);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryBackground,
      appBar: AppBar(
        title: const Text(
          'Bursa Valuta Lintas Masa',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: AppTheme.mataramGold,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.mataramGold),
            )
          : SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status API
                  Row(
                    children: [
                      const Icon(
                        Icons.satellite_alt,
                        size: 16,
                        color: Colors.green,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Sinkronisasi API: $_lastUpdate',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 25),

                  // ================= FITUR 1: GULDEN TO MODERN =================
                  const Text(
                    'Valuasi Historis Hindia Belanda',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.darkIron,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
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
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Masukkan Nilai Gulden Kuno:',
                          style: TextStyle(fontSize: 13, color: Colors.grey),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _guldenController,
                          keyboardType: TextInputType.number,
                          onChanged: _calculateGulden,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.colonialRed,
                          ),
                          decoration: InputDecoration(
                            prefixText: 'ƒ  ',
                            prefixStyle: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.colonialRed,
                            ),
                            filled: true,
                            fillColor: Colors.grey.shade50,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 15),
                          child: Center(
                            child: Icon(
                              Icons.keyboard_double_arrow_down,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: AppTheme.mataramGold.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Pewaris Modern (Euro):',
                                    style: TextStyle(color: Colors.black54),
                                  ),
                                  const SizedBox(width: 10), // Jarak aman
                                  Expanded(
                                    child: Align(
                                      alignment: Alignment.centerRight,
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          _formatCurrency(_resultEuro, '€'),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(height: 20),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Daya Beli (Rupiah):',
                                    style: TextStyle(color: Colors.black54),
                                  ),
                                  const SizedBox(width: 10), // Jarak aman
                                  Expanded(
                                    child: Align(
                                      alignment: Alignment.centerRight,
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          _formatCurrency(
                                            _resultRupiahFromGulden,
                                            'Rp',
                                          ),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 18,
                                            color: AppTheme.colonialRed,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 35),

                  // ================= FITUR 2: KONVERSI MODERN DUA ARAH =================
                  const Text(
                    'Konversi Mata Uang Dua Arah',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.darkIron,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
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
                    ),
                    child: Column(
                      children: [
                        // Input Asal
                        Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: _buildCurrencyDropdown(
                                value: _fromCurrency,
                                onChanged: (val) {
                                  setState(() => _fromCurrency = val!);
                                  _calculateModern();
                                },
                              ),
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              flex: 3,
                              child: TextField(
                                controller: _modernController,
                                keyboardType: TextInputType.number,
                                onChanged: (val) => _calculateModern(),
                                textAlign: TextAlign.right,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                                decoration: const InputDecoration(
                                  hintText: '0',
                                  border: InputBorder.none,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 30),
                        // Swap Button
                        InkWell(
                          onTap: () {
                            setState(() {
                              String temp = _fromCurrency;
                              _fromCurrency = _toCurrency;
                              _toCurrency = temp;
                            });
                            _calculateModern();
                          },
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.swap_vert,
                              color: AppTheme.mataramGold,
                            ),
                          ),
                        ),
                        const Divider(height: 30),
                        // Output Tujuan
                        Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: _buildCurrencyDropdown(
                                value: _toCurrency,
                                onChanged: (val) {
                                  setState(() => _toCurrency = val!);
                                  _calculateModern();
                                },
                              ),
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              flex: 3,
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    _formatCurrency(_modernResult, ''),
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.mataramGold,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
    );
  }

  Widget _buildCurrencyDropdown({
    required String value,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        isExpanded: true,
        value: value,
        icon: const Icon(Icons.arrow_drop_down, color: AppTheme.mataramGold),
        items: _supportedCurrencies.map((String curr) {
          return DropdownMenuItem<String>(
            value: curr,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  curr,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  _currencyLabels[curr]!,
                  style: const TextStyle(fontSize: 10, color: Colors.grey),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          );
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }

  @override
  void dispose() {
    _guldenController.dispose();
    _modernController.dispose();
    super.dispose();
  }
}
