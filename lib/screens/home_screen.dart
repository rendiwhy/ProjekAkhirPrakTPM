import 'dart:async';
import 'dart:math';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:showcaseview/showcaseview.dart';
import '../core/theme.dart';
import '../core/data.dart';
import '../models/place_model.dart';
import '../services/notification_service.dart';

import 'minigame_screen.dart';
import 'transmisi_screen.dart';
import 'profile_screen.dart';
import 'calendar_screen.dart';
import 'currency_screen.dart';
import 'global_clock_screen.dart';
import 'detail_screen.dart';
import '../data/local/sqlite_helper.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey _keyGuncang = GlobalKey();
  final GlobalKey _keyLokasi = GlobalKey();
  final GlobalKey _keyUtilitas = GlobalKey();
  final GlobalKey _keyPencarian = GlobalKey();
  final GlobalKey _keyFilter = GlobalKey();

  int _selectedIndex = 0;
  StreamSubscription<UserAccelerometerEvent>? _accelSubscription;
  bool _isShaking = false;

  bool _isGlitching = false;
  Color _glitchColor = Colors.transparent;
  Offset _glitchOffset = Offset.zero;

  Position? _currentPosition;
  String _currentAddress = "Memindai wilayah...";
  bool _isLoadingLocation = true;

  bool _hasShownRadarNotif = false;

  String _searchQuery = '';
  String _selectedEra = 'Semua';
  final List<String> _eraList = [
    'Semua',
    'Mataram Islam',
    'Kolonial Belanda',
    'Kemerdekaan',
  ];

  late List<PlaceModel> _allPlaces;

  @override
  void initState() {
    super.initState();
    _allPlaces = List.from(historicalPlaces);
    _initShakeSensor();
    _getCurrentLocation();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final user = await SQLiteHelper.instance.getActiveUser();
      if (user != null && mounted) {
        int userId = user['id'];
        bool hasSeen = await SQLiteHelper.instance.hasSeenTutorial(
          userId,
          'home',
        );

        if (!hasSeen && mounted) {
          // FOKUS PERBAIKAN: Menghapus context dari get()
          ShowcaseView.get().startShowCase([
            _keyGuncang,
            _keyLokasi,
            _keyUtilitas,
            _keyPencarian,
            _keyFilter,
          ]);
          await SQLiteHelper.instance.setTutorialSeen(userId, 'home');
        }
      }
    });
  }

  Future<void> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (mounted) {
        setState(() {
          _isLoadingLocation = false;
          _currentAddress = "GPS Nonaktif";
        });
      }
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        if (mounted) {
          setState(() {
            _isLoadingLocation = false;
            _currentAddress = "Izin ditolak";
          });
        }
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      if (mounted) {
        setState(() {
          _isLoadingLocation = false;
          _currentAddress = "Izin diblokir permanen";
        });
      }
      return;
    }

    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        _currentAddress = "${place.subLocality}, ${place.locality}";
      }
    } catch (e) {
      _currentAddress = "Wilayah tidak diketahui";
    }

    if (mounted) {
      setState(() {
        _currentPosition = position;
        for (var place in _allPlaces) {
          place.distanceInMeters = Geolocator.distanceBetween(
            position.latitude,
            position.longitude,
            place.lat,
            place.lng,
          );
        }
        _allPlaces.sort(
          (a, b) => a.distanceInMeters.compareTo(b.distanceInMeters),
        );
        _isLoadingLocation = false;

        if (!_hasShownRadarNotif &&
            _allPlaces.isNotEmpty &&
            _allPlaces.first.distanceInMeters < 500) {
          NotificationService().showRadarNotification(_allPlaces.first.title);
          _hasShownRadarNotif = true;
        }
      });
    }
  }

  String _formatDistance(double meters) {
    if (meters == 0.0) return "Menghitung...";
    if (meters < 1000) return "${meters.toStringAsFixed(0)} m";
    return "${(meters / 1000).toStringAsFixed(1)} km";
  }

  void _initShakeSensor() {
    _accelSubscription = userAccelerometerEventStream().listen((event) {
      if (_selectedIndex != 0) return;
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;

      if (event.x.abs() > 25.0 ||
          event.y.abs() > 25.0 ||
          event.z.abs() > 25.0) {
        if (!_isShaking) {
          _isShaking = true;
          _triggerTimeJumpGlitch();

          Future.delayed(const Duration(seconds: 3), () {
            if (mounted) setState(() => _isShaking = false);
          });
        }
      }
    });
  }

  Future<void> _triggerTimeJumpGlitch() async {
    if (_isGlitching) return;

    List<String> pureEras = [
      'Mataram Islam',
      'Kolonial Belanda',
      'Kemerdekaan',
    ];
    int currentIndex = pureEras.indexOf(_selectedEra);
    int nextIndex = (currentIndex + 1) % pureEras.length;
    String targetEra = pureEras[nextIndex];

    setState(() {
      _isGlitching = true;
      _selectedEra = targetEra;
    });

    final random = Random();
    List<Color> flashColors = [
      Colors.cyanAccent.withOpacity(0.5),
      AppTheme.colonialRed.withOpacity(0.5),
      Colors.white.withOpacity(0.8),
      Colors.transparent,
      Colors.redAccent.withOpacity(0.4),
      Colors.white,
    ];

    for (int i = 0; i < 10; i++) {
      if (!mounted) return;
      setState(() {
        _glitchOffset = Offset(
          random.nextDouble() * 30 - 15,
          random.nextDouble() * 30 - 15,
        );
        _glitchColor = flashColors[i % flashColors.length];
      });
      await Future.delayed(const Duration(milliseconds: 60));
    }

    if (mounted) {
      setState(() {
        _glitchOffset = Offset.zero;
        _glitchColor = Colors.transparent;
        _isGlitching = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '⚡ Loncatan berhasil! Selamat datang di Era $targetEra.',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: AppTheme.mataramGold,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  void dispose() {
    _accelSubscription?.cancel();
    super.dispose();
  }

  List<PlaceModel> get _filteredPlaces {
    return _allPlaces.where((place) {
      final matchesEra = _selectedEra == 'Semua' || place.era == _selectedEra;
      final matchesSearch = place.title.toLowerCase().contains(
        _searchQuery.toLowerCase(),
      );
      return matchesEra && matchesSearch;
    }).toList();
  }

  void _showFilterModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Filter Era Sejarah',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: _eraList.map((era) {
                      final isSelected = _selectedEra == era;
                      return ChoiceChip(
                        label: Text(
                          era,
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : AppTheme.darkIron,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: AppTheme.mataramGold,
                        backgroundColor: AppTheme.primaryBackground,
                        onSelected: (selected) {
                          if (selected) {
                            setState(() => _selectedEra = era);
                            setModalState(() => _selectedEra = era);
                            Navigator.pop(context);
                          }
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        );
      },
    );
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

  Widget _buildDashboard() {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Showcase.withWidget(
                      key: _keyGuncang,
                      container: _buildKajaTooltip(
                        'Salam, Kula Kaja!',
                        'Goyangkan HP Anda kuat-kuat untuk berpindah dimensi waktu secara instan!',
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Sugeng Rawuh,',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey,
                              fontStyle: FontStyle.italic,
                              letterSpacing: 0.5,
                            ),
                          ),
                          Text(
                            'Pengembara Masa',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.mataramGold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Showcase.withWidget(
                      key: _keyLokasi,
                      container: _buildKajaTooltip(
                        'Radar Dimensi',
                        'Ketuk tombol merah ini untuk melacak dan mengurutkan arsip sejarah terdekat dari posisi Anda!',
                      ),
                      child: InkWell(
                        onTap: () {
                          setState(() => _isLoadingLocation = true);
                          _getCurrentLocation();
                        },
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.colonialRed,
                            borderRadius: BorderRadius.circular(15),
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.colonialRed.withOpacity(0.4),
                                blurRadius: 10,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: _isLoadingLocation
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(
                                  Icons.my_location,
                                  color: Colors.white,
                                  size: 24,
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (_currentPosition != null) ...[
                  const SizedBox(height: 15),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.green.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.satellite_alt,
                          size: 18,
                          color: Colors.green,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _currentAddress,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'Lat: ${_currentPosition!.latitude.toStringAsFixed(5)}, Lng: ${_currentPosition!.longitude.toStringAsFixed(5)}',
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 25),
                const Text(
                  'Utilitas Sistem',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Showcase.withWidget(
                  key: _keyUtilitas,
                  container: _buildKajaTooltip(
                    'Fasilitas Penjelajah',
                    'Akses arsip kalender, kalkulator konversi valuta masa lalu, dan jam lintas benua di sini.',
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: Row(
                      children: [
                        _buildUtilityButton(
                          'Kalender',
                          Icons.calendar_month,
                          const CalendarScreen(),
                        ),
                        _buildUtilityButton(
                          'Valuta',
                          Icons.monetization_on,
                          const CurrencyScreen(),
                        ),
                        _buildUtilityButton(
                          'Jam Global',
                          Icons.language,
                          const GlobalClockScreen(),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                Row(
                  children: [
                    Expanded(
                      child: Showcase.withWidget(
                        key: _keyPencarian,
                        container: _buildKajaTooltip(
                          'Buku Indeks',
                          'Gunakan kolom ini untuk mencari arsip riwayat lokasi tertentu secara spesifik.',
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(15),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 10,
                              ),
                            ],
                          ),
                          child: TextField(
                            onChanged: (value) =>
                                setState(() => _searchQuery = value),
                            decoration: const InputDecoration(
                              hintText: 'Cari arsip sejarah...',
                              prefixIcon: Icon(
                                Icons.search,
                                color: AppTheme.mataramGold,
                              ),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 15,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Showcase.withWidget(
                      key: _keyFilter,
                      container: _buildKajaTooltip(
                        'Saringan Arsip',
                        'Ketuk corong ini jika Anda hanya ingin memfokuskan bacaan pada satu zaman tertentu saja.',
                      ),
                      child: InkWell(
                        onTap: _showFilterModal,
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: _selectedEra != 'Semua'
                                ? AppTheme.mataramGold
                                : Colors.white,
                            borderRadius: BorderRadius.circular(15),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 10,
                              ),
                            ],
                            border: Border.all(
                              color: _selectedEra != 'Semua'
                                  ? AppTheme.mataramGold
                                  : Colors.grey.shade200,
                            ),
                          ),
                          child: Icon(
                            Icons.tune,
                            color: _selectedEra != 'Semua'
                                ? Colors.white
                                : AppTheme.mataramGold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 25),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Arsip Lokasi',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'diurutkan dari yang terdekat',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade500,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      _selectedEra,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.mataramGold,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              final place = _filteredPlaces[index];
              return _buildPlaceCard(place);
            }, childCount: _filteredPlaces.length),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 30)),
      ],
    );
  }

  Widget _buildUtilityButton(String title, IconData icon, Widget destination) {
    return Container(
      margin: const EdgeInsets.only(right: 15),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => Get.to(() => destination),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Row(
              children: [
                Icon(icon, color: AppTheme.mataramGold, size: 20),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkIron,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceCard(PlaceModel place) {
    return GestureDetector(
      onTap: () {
        Get.to(() => DetailScreen(place: place));
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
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
        child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(15),
                bottomLeft: Radius.circular(15),
              ),
              child: SizedBox(
                width: 100,
                height: 100,
                child: Image.asset(
                  place.imageOld,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: Colors.grey.shade300,
                    child: const Icon(
                      Icons.image_not_supported,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.mataramGold.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        place.era,
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppTheme.mataramGold,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      place.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.darkIron,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          size: 14,
                          color: AppTheme.colonialRed,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _formatDistance(place.distanceInMeters),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(15),
              child: Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBodyContent() {
    if (_selectedIndex == 0) return _buildDashboard();
    if (_selectedIndex == 1) return const MinigameScreen();
    if (_selectedIndex == 2) return const TransmisiScreen();
    if (_selectedIndex == 3) return const ProfileScreen();
    return const Center(child: Text('Anomali Tab Terdeteksi'));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryBackground,
      appBar: AppBar(
        title: const Text(
          'KalaJogja',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        centerTitle: true,
        backgroundColor: AppTheme.mataramGold,
        elevation: 0,
      ),
      body: Stack(
        children: [
          Transform.translate(
            offset: _glitchOffset,
            child: SafeArea(child: _buildBodyContent()),
          ),
          if (_isGlitching)
            IgnorePointer(
              child: Container(
                color: _glitchColor,
                width: double.infinity,
                height: double.infinity,
              ),
            ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 15,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) => setState(() => _selectedIndex = index),
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: AppTheme.mataramGold,
          unselectedItemColor: Colors.grey,
          showUnselectedLabels: true,
          selectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
          unselectedLabelStyle: const TextStyle(fontSize: 11),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.explore_rounded),
              label: 'Beranda',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.sports_esports_rounded),
              label: 'Pusaka',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.satellite_alt_rounded),
              label: 'Transmisi',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_rounded),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}
