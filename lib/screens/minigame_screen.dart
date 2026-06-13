import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import '../core/theme.dart';
import '../services/notification_service.dart'; // TAMBAHAN: Import servis

class MinigameScreen extends StatefulWidget {
  const MinigameScreen({super.key});

  @override
  State<MinigameScreen> createState() => _MinigameScreenState();
}

class _MinigameScreenState extends State<MinigameScreen> {
  final int _targetWinScore = 30;

  bool _isPlaying = false;
  bool _isGameOver = false;
  bool _isVictory = false;
  int _score = 0;
  int _health = 3;

  double _playerX = 0.0;
  final List<Map<String, double>> _enemies = [];
  Timer? _gameLoop;
  final Random _random = Random();
  StreamSubscription<GyroscopeEvent>? _gyroSub;

  @override
  void dispose() {
    _gameLoop?.cancel();
    _gyroSub?.cancel();
    super.dispose();
  }

  void _startGame() {
    setState(() {
      _isPlaying = true;
      _isGameOver = false;
      _isVictory = false;
      _score = 0;
      _health = 3;
      _playerX = 0.0;
      _enemies.clear();
    });

    _gyroSub = gyroscopeEventStream().listen((event) {
      if (!_isPlaying) return;
      setState(() {
        _playerX += event.y * 0.15;
        _playerX = _playerX.clamp(-1.0, 1.0);
      });
    });

    _gameLoop = Timer.periodic(const Duration(milliseconds: 20), (timer) {
      _updateGame();
    });
  }

  void _updateGame() {
    setState(() {
      if (_score >= _targetWinScore) {
        _gameWon();
        return;
      }

      for (var enemy in _enemies) {
        enemy['y'] = enemy['y']! + 0.035;
      }

      _enemies.removeWhere((enemy) {
        if (enemy['y']! > 1.2) {
          _score++;
          return true;
        }
        return false;
      });

      int spawnRate = 4 + (_score ~/ 8);
      if (_random.nextInt(100) < spawnRate) {
        _enemies.add({'x': (_random.nextDouble() * 2) - 1, 'y': -1.2});
      }

      _enemies.removeWhere((enemy) {
        bool isHitY = enemy['y']! > 0.7 && enemy['y']! < 0.9;
        bool isHitX = (enemy['x']! - _playerX).abs() < 0.25;

        if (isHitX && isHitY) {
          _health--;
          if (_health <= 0) _gameOver();
          return true;
        }
        return false;
      });
    });
  }

  void _gameOver() {
    _isPlaying = false;
    _isGameOver = true;
    _gameLoop?.cancel();
    _gyroSub?.cancel();
    setState(() {});
  }

  void _gameWon() {
    _isPlaying = false;
    _isVictory = true;
    _gameLoop?.cancel();
    _gyroSub?.cancel();

    // TAMBAHAN: Memanggil notifikasi saat menang
    NotificationService().showMissionSuccessNotification();

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.darkIron,
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: const AssetImage('assets/images/keraton_old.jpg'),
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(
                  AppTheme.darkIron.withOpacity(0.85),
                  BlendMode.darken,
                ),
              ),
            ),
          ),

          if (_isPlaying || _isGameOver || _isVictory) ...[
            ..._enemies.map((enemy) {
              return Align(
                alignment: Alignment(enemy['x']!, enemy['y']!),
                child: Container(
                  width: 35,
                  height: 35,
                  decoration: const BoxDecoration(
                    color: AppTheme.colonialRed,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black54,
                        blurRadius: 5,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.whatshot,
                      color: Colors.yellowAccent,
                      size: 20,
                    ),
                  ),
                ),
              );
            }),

            Align(
              alignment: Alignment(_playerX, 0.8),
              child: Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppTheme.mataramGold,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.mataramGold.withOpacity(0.5),
                      blurRadius: 15,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: const Center(
                  child: Icon(
                    Icons.shield_rounded,
                    color: AppTheme.darkIron,
                    size: 35,
                  ),
                ),
              ),
            ),

            Positioned(
              top: MediaQuery.of(context).padding.top + 10,
              left: 20,
              right: 20,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: List.generate(3, (index) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 5),
                        child: Icon(
                          index < _health
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: AppTheme.colonialRed,
                          size: 28,
                        ),
                      );
                    }),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.darkIron.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppTheme.mataramGold,
                        width: 1.5,
                      ),
                    ),
                    child: Text(
                      '$_score / $_targetWinScore',
                      style: AppTheme.headlineStyle.copyWith(
                        color: AppTheme.mataramGold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          if (!_isPlaying)
            Container(
              color: AppTheme.darkIron.withOpacity(0.9),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _isVictory
                        ? Icons.emoji_events_rounded
                        : (_isGameOver
                              ? Icons.shield_outlined
                              : Icons.explore_rounded),
                    color: _isVictory
                        ? AppTheme.mataramGold
                        : (_isGameOver
                              ? AppTheme.colonialRed
                              : AppTheme.vintagePaper),
                    size: 90,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    _isVictory
                        ? 'PUSAKA TERSAMAT!'
                        : (_isGameOver ? 'PERISAI HANCUR!' : 'EVAKUASI PUSAKA'),
                    textAlign: TextAlign.center,
                    style: AppTheme.headlineStyle.copyWith(
                      color: _isVictory
                          ? AppTheme.mataramGold
                          : (_isGameOver
                                ? AppTheme.colonialRed
                                : AppTheme.vintagePaper),
                      fontSize: 32,
                    ),
                  ),
                  if (_isGameOver || _isVictory) ...[
                    const SizedBox(height: 15),
                    Text(
                      'Pencapaian: $_score',
                      style: AppTheme.bodyStyle.copyWith(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  Text(
                    'Miringkan perangkat secara presisi (Giroskop) untuk menghindari barisan meriam penjajah. Amankan pusaka hingga garis akhir!',
                    textAlign: TextAlign.center,
                    style: AppTheme.bodyStyle.copyWith(
                      color: Colors.grey.shade400,
                      height: 1.5,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 40),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.mataramGold,
                      foregroundColor: AppTheme.darkIron,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 40,
                        vertical: 15,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      elevation: 8,
                    ),
                    onPressed: _startGame,
                    child: Text(
                      _isGameOver || _isVictory
                          ? 'ULANGI MISI'
                          : 'MULAI EVAKUASI',
                      style: AppTheme.bodyStyle.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
