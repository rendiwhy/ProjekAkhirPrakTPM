import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:showcaseview/showcaseview.dart';
import '../models/place_model.dart';
import '../core/theme.dart';
import 'chat_screen.dart';
import '../data/local/sqlite_helper.dart';

class DetailScreen extends StatefulWidget {
  final PlaceModel place;
  const DetailScreen({super.key, required this.place});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final GlobalKey _keySlider = GlobalKey();
  final GlobalKey _keyArsip = GlobalKey();
  final GlobalKey _keyAI = GlobalKey();
  final GlobalKey _keyMaps = GlobalKey();

  final ScrollController _scrollController = ScrollController();

  double _sliderPosition = 0.5;
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final user = await SQLiteHelper.instance.getActiveUser();
      if (user != null && mounted) {
        int userId = user['id'];
        bool hasSeen = await SQLiteHelper.instance.hasSeenTutorial(
          userId,
          'detail',
        );

        if (!hasSeen && mounted) {
          // FOKUS PERBAIKAN: Menghapus context dari get()
          ShowcaseView.get().startShowCase([
            _keySlider,
            _keyArsip,
            _keyAI,
            _keyMaps,
          ]);
          await SQLiteHelper.instance.setTutorialSeen(userId, 'detail');
        }
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Widget _buildKajaTooltip(String title, String desc) {
    return Container(
      width: MediaQuery.of(context).size.width - 60,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppTheme.vintagePaper,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppTheme.mataramGold, width: 2),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 55,
            height: 55,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.colonialRed, width: 2),
              color: Colors.white,
              image: const DecorationImage(
                image: AssetImage('assets/images/kaja.jpg'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: AppTheme.colonialRed,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  desc,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.darkIron,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _bukaGoogleMaps() async {
    final Uri url = Uri.parse(widget.place.mapUrl);

    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        throw 'Aplikasi peta tidak ditemukan.';
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal membuka koordinat peta dimensi.'),
            backgroundColor: AppTheme.colonialRed,
          ),
        );
      }
    }
  }

  Widget _buildInteractiveText(BuildContext context, String text) {
    final RegExp exp = RegExp(
      r'(\d+\.?\d*)\s*(Gulden|gulden)',
      caseSensitive: false,
    );
    final Iterable<RegExpMatch> matches = exp.allMatches(text);

    if (matches.isEmpty) {
      return Text(
        text,
        textAlign: TextAlign.justify,
        maxLines: _isExpanded ? null : 5,
        overflow: _isExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 15,
          height: 1.8,
          color: Colors.black87,
        ),
      );
    }

    List<TextSpan> spans = [];
    int start = 0;

    for (RegExpMatch match in matches) {
      if (match.start > start) {
        spans.add(
          TextSpan(
            text: text.substring(start, match.start),
            style: const TextStyle(color: Colors.black87),
          ),
        );
      }

      final String matchText = match.group(0)!;
      final double guldenValue = double.tryParse(match.group(1)!) ?? 0.0;

      spans.add(
        TextSpan(
          text: matchText,
          style: const TextStyle(
            color: AppTheme.colonialRed,
            fontWeight: FontWeight.bold,
            decoration: TextDecoration.underline,
          ),
          recognizer: TapGestureRecognizer()
            ..onTap = () => _showValutaModal(context, matchText, guldenValue),
        ),
      );
      start = match.end;
    }

    if (start < text.length) {
      spans.add(
        TextSpan(
          text: text.substring(start),
          style: const TextStyle(color: Colors.black87),
        ),
      );
    }

    return RichText(
      textAlign: TextAlign.justify,
      maxLines: _isExpanded ? null : 5,
      overflow: _isExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
      text: TextSpan(
        style: const TextStyle(fontSize: 15, height: 1.8, fontFamily: 'Roboto'),
        children: spans,
      ),
    );
  }

  void _showValutaModal(
    BuildContext context,
    String rawText,
    double guldenValue,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        bool isLoading = true;
        String rawJson = '';
        double convertedRupiah = 0.0;
        double euroValue = 0.0;
        bool showJson = false;

        return StatefulBuilder(
          builder: (context, setModalState) {
            if (isLoading && rawJson.isEmpty) {
              _fetchExchangeRate().then((response) {
                if (mounted) {
                  setModalState(() {
                    rawJson = response['raw'];
                    euroValue = guldenValue / 2.20371;
                    convertedRupiah = euroValue * (response['rate'] as double);
                    isLoading = false;
                  });
                }
              });
            }

            return Container(
              padding: const EdgeInsets.all(25),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.monetization_on,
                            color: AppTheme.mataramGold,
                            size: 28,
                          ),
                          SizedBox(width: 10),
                          Text(
                            'Kalkulasi Valuta Historis',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.code,
                          color: showJson ? AppTheme.colonialRed : Colors.grey,
                        ),
                        tooltip: 'Lihat Raw JSON API',
                        onPressed: () =>
                            setModalState(() => showJson = !showJson),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  if (isLoading)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 30),
                        child: Column(
                          children: [
                            CircularProgressIndicator(
                              color: AppTheme.mataramGold,
                            ),
                            SizedBox(height: 15),
                            Text(
                              'Menyambungkan ke Server Valuta Asing...',
                              style: TextStyle(
                                color: Colors.grey,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildValutaRow(
                          'Nilai Historis',
                          rawText,
                          Colors.black87,
                        ),
                        const Divider(height: 20),
                        _buildValutaRow(
                          'Ekuivalen Euro (Baku)',
                          '€ ${euroValue.toStringAsFixed(2)}',
                          Colors.black54,
                        ),
                        const Divider(height: 20),
                        _buildValutaRow(
                          'Estimasi Rupiah Kini',
                          NumberFormat.currency(
                            locale: 'id_ID',
                            symbol: 'Rp ',
                            decimalDigits: 0,
                          ).format(convertedRupiah),
                          AppTheme.colonialRed,
                          isBold: true,
                        ),

                        if (showJson) ...[
                          const SizedBox(height: 20),
                          Container(
                            padding: const EdgeInsets.all(10),
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: AppTheme.darkIron,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              rawJson,
                              style: const TextStyle(
                                color: Colors.greenAccent,
                                fontFamily: 'monospace',
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],

                        const SizedBox(height: 25),
                        Row(
                          children: [
                            const Icon(
                              Icons.sync,
                              size: 12,
                              color: Colors.grey,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              'Live Rate via ExchangeRate-API  •  ${DateFormat('dd MMM yyyy, HH:mm').format(DateTime.now())} WIB',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  const SizedBox(height: 10),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<Map<String, dynamic>> _fetchExchangeRate() async {
    try {
      final response = await http.get(
        Uri.parse('https://open.er-api.com/v6/latest/EUR'),
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {
          'raw':
              const JsonEncoder.withIndent(
                '  ',
              ).convert(data).substring(0, 300) +
              '\n  ...\n}',
          'rate': data['rates']['IDR'] ?? 17500.0,
        };
      }
    } catch (e) {
      return {
        'raw':
            '{\n  "error": "Offline Mode",\n  "base": "EUR",\n  "rates": {"IDR": 17650.0}\n}',
        'rate': 17650.0,
      };
    }
    return {'raw': 'Error', 'rate': 17650.0};
  }

  Widget _buildValutaRow(
    String label,
    String value,
    Color color, {
    bool isBold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 14, color: Colors.grey)),
        Text(
          value,
          style: TextStyle(
            fontSize: isBold ? 20 : 16,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        controller: _scrollController,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Showcase.withWidget(
                  key: _keySlider,
                  container: _buildKajaTooltip(
                    'Lensa Waktu',
                    'Sentuh dan geser garis tengah ini untuk melihat perbedaan wujud lokasi di masa lalu dan masa kini.',
                  ),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return GestureDetector(
                          onHorizontalDragUpdate: (details) {
                            setState(() {
                              _sliderPosition +=
                                  details.delta.dx / constraints.maxWidth;
                              _sliderPosition = _sliderPosition.clamp(0.0, 1.0);
                            });
                          },
                          child: Stack(
                            children: [
                              SizedBox(
                                width: constraints.maxWidth,
                                height: constraints.maxHeight,
                                child: Image.asset(
                                  widget.place.image,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      Container(
                                        color: Colors.grey[300],
                                        child: const Center(
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Icon(
                                                Icons.broken_image,
                                                size: 40,
                                                color: Colors.grey,
                                              ),
                                              Text(
                                                "Masa Kini",
                                                style: TextStyle(
                                                  color: Colors.grey,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                ),
                              ),
                              ClipRect(
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  widthFactor: _sliderPosition,
                                  child: SizedBox(
                                    width: constraints.maxWidth,
                                    height: constraints.maxHeight,
                                    child: Image.asset(
                                      widget.place.imageOld,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (
                                            context,
                                            error,
                                            stackTrace,
                                          ) => Container(
                                            color: Colors.grey[400],
                                            child: const Center(
                                              child: Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Icon(
                                                    Icons.history,
                                                    size: 40,
                                                    color: Colors.white70,
                                                  ),
                                                  Text(
                                                    "Masa Lalu",
                                                    style: TextStyle(
                                                      color: Colors.white70,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                left:
                                    (constraints.maxWidth * _sliderPosition) -
                                    1.5,
                                top: 0,
                                bottom: 0,
                                child: Container(width: 3, color: Colors.white),
                              ),
                              Positioned(
                                left:
                                    (constraints.maxWidth * _sliderPosition) -
                                    18,
                                top: (constraints.maxHeight / 2) - 18,
                                child: Container(
                                  width: 36,
                                  height: 36,
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black45,
                                        blurRadius: 4,
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.compare_arrows,
                                    size: 20,
                                    color: AppTheme.mataramGold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
                Positioned(
                  top: 40,
                  left: 15,
                  child: CircleAvatar(
                    backgroundColor: Colors.black54,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 10,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black87.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        "◄ Geser untuk Pergi ke Masa Lalu ►",
                        style: TextStyle(color: Colors.white, fontSize: 11),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: Colors.black87,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(
                      'Era ${widget.place.era}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Text(
                    widget.place.title,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.mataramGold.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Jarak ke Garis Waktu: ${widget.place.distanceInMeters < 1000 ? "${widget.place.distanceInMeters.toStringAsFixed(0)} meter" : "${(widget.place.distanceInMeters / 1000).toStringAsFixed(1)} km"}',
                      style: const TextStyle(
                        color: AppTheme.mataramGold,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  const Text(
                    'Arsip Sejarah',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                  const SizedBox(height: 15),

                  Showcase.withWidget(
                    key: _keyArsip,
                    container: _buildKajaTooltip(
                      'Sandi Uang Kuno',
                      'Baca rentetan arsipnya! Jika Anda melihat teks angka dengan tulisan "Gulden", ketuklah untuk membedah kalkulasi nilainya di masa sekarang.',
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AnimatedSize(
                          duration: const Duration(milliseconds: 300),
                          alignment: Alignment.topCenter,
                          curve: Curves.easeInOut,
                          child: _buildInteractiveText(
                            context,
                            widget.place.fullDesc,
                          ),
                        ),
                        const SizedBox(height: 8),
                        InkWell(
                          onTap: () {
                            setState(() {
                              _isExpanded = !_isExpanded;
                            });
                          },
                          child: Text(
                            _isExpanded
                                ? 'Tutup Arsip ▴'
                                : 'Baca Selengkapnya ▾',
                            style: const TextStyle(
                              color: AppTheme.colonialRed,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  Showcase.withWidget(
                    key: _keyAI,
                    container: _buildKajaTooltip(
                      'Transmisi Roh AI',
                      'Ketuk tombol emas ini untuk memanggil sosok tokoh bersejarah dari masa lalu dan berbincanglah langsung dengannya!',
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.mataramGold,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          elevation: 5,
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  ChatScreen(place: widget.place),
                            ),
                          );
                        },
                        icon: const Icon(Icons.psychology, size: 28),
                        label: const Text(
                          'TRANSMISI SANDI KE TOKOH MASA INI',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  Showcase.withWidget(
                    key: _keyMaps,
                    container: _buildKajaTooltip(
                      'Kompas Nyata',
                      'Ketuk tombol merah ini dan Kaja akan membuka rute GPS ajaib untuk menuntun Anda ke lokasi aslinya!',
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.colonialRed,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          elevation: 5,
                        ),
                        onPressed: _bukaGoogleMaps,
                        icon: const Icon(Icons.map_rounded, size: 28),
                        label: const Text(
                          'BUKA RUTE LOKASI (MAPS)',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
