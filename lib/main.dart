import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'river_raid_game.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock orientation to portrait for mobile
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const RiverRaidApp());
}

class RiverRaidApp extends StatelessWidget {
  const RiverRaidApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'River Raid',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        brightness: Brightness.dark,
      ),
      home: const GameScreen(),
    );
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({Key? key}) : super(key: key);

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final RiverRaidGame game;

  @override
  void initState() {
    super.initState();
    game = RiverRaidGame();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          GameWidget(game: game),
          const Positioned.fill(
            child: IgnorePointer(child: CustomPaint(painter: _Scanlines())),
          ),
          Positioned(
            top: 40,
            left: 20,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.65),
                border: Border.all(color: const Color(0xFFF8D038), width: 2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ValueListenableBuilder<int>(
                    valueListenable: game.scoreNotifier,
                    builder: (context, score, child) {
                      return Text(
                        'Score: $score',
                        style: const TextStyle(
                          color: Color(0xFFF8D038),
                          fontSize: 20,
                          fontFamily: 'monospace',
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      );
                    },
                  ),
                  ValueListenableBuilder<int>(
                    valueListenable: game.topScoreNotifier,
                    builder: (context, score, child) {
                      return Text(
                        'Top: $score',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontFamily: 'monospace',
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      );
                    },
                  ),
                  ValueListenableBuilder<double>(
                    valueListenable: game.fuelNotifier,
                    builder: (context, fuel, child) {
                      final low = fuel < 25;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            low
                                ? 'Fuel: ${fuel.toStringAsFixed(0)}% LOW!'
                                : 'Fuel: ${fuel.toStringAsFixed(0)}%',
                            style: TextStyle(
                              color: low ? Colors.redAccent : Colors.white,
                              fontSize: 20,
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          // Segmented arcade fuel gauge: 10 pixel blocks.
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (var i = 0; i < 10; i++)
                                Container(
                                  width: 12,
                                  height: 10,
                                  margin: const EdgeInsets.only(right: 3),
                                  color: fuel / 10 > i
                                      ? (low
                                          ? const Color(0xFFD82818)
                                          : (fuel < 50
                                              ? const Color(0xFFF87818)
                                              : const Color(0xFF4CA83C)))
                                      : Colors.white24,
                                ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                  ValueListenableBuilder<int>(
                    valueListenable: game.levelNotifier,
                    builder: (context, level, child) {
                      return Text(
                        'Level: $level',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontFamily: 'monospace',
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      );
                    },
                  ),
                  ValueListenableBuilder<int>(
                    valueListenable: game.livesNotifier,
                    builder: (context, lives, child) {
                      return Text(
                        'Lives: $lives ${'▲' * lives.clamp(0, 5)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontFamily: 'monospace',
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          ValueListenableBuilder<GamePhase>(
            valueListenable: game.gamePhaseNotifier,
            builder: (context, phase, child) {
              if (phase != GamePhase.start) return const SizedBox.shrink();
              return Container(
                color: Colors.black.withValues(alpha: 0.7),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Text(
                        'RIVER RAID',
                        style: TextStyle(
                          color: Color(0xFFF8D038),
                          fontSize: 48,
                          shadows: [
                            Shadow(
                                color: Color(0xFFD82818), offset: Offset(4, 4)),
                            Shadow(color: Colors.black, offset: Offset(8, 8)),
                          ],
                          fontFamily: 'monospace',
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      ),
                      SizedBox(height: 16),
                      Text(
                        'INSERT COIN\nPRESS ENTER/SPACE OR TAP TO START\nArrows/WASD move · Space fire · P pause\nDrag to steer on touch',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          Positioned(
            top: 40,
            right: 20,
            child: ValueListenableBuilder<GamePhase>(
              valueListenable: game.gamePhaseNotifier,
              builder: (context, phase, child) {
                if (phase != GamePhase.running && phase != GamePhase.paused) {
                  return const SizedBox.shrink();
                }
                return IconButton(
                  onPressed: game.togglePause,
                  icon: Icon(
                    phase == GamePhase.paused ? Icons.play_arrow : Icons.pause,
                    color: Colors.white,
                    size: 32,
                  ),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.black.withValues(alpha: 0.5),
                  ),
                );
              },
            ),
          ),
          ValueListenableBuilder<GamePhase>(
            valueListenable: game.gamePhaseNotifier,
            builder: (context, phase, child) {
              if (phase != GamePhase.paused) return const SizedBox.shrink();
              return Container(
                color: Colors.black.withValues(alpha: 0.6),
                child: const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('PAUSED',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 44,
                              fontWeight: FontWeight.bold)),
                      SizedBox(height: 12),
                      Text('Press P / Esc or tap to resume',
                          style:
                              TextStyle(color: Colors.white70, fontSize: 17)),
                    ],
                  ),
                ),
              );
            },
          ),
          ValueListenableBuilder<GamePhase>(
            valueListenable: game.gamePhaseNotifier,
            builder: (context, phase, child) {
              if (phase != GamePhase.gameOver) return const SizedBox.shrink();
              return Container(
                color: Colors.black.withValues(alpha: 0.7),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'GAME OVER',
                        style: TextStyle(
                          color: Colors.red,
                          fontSize: 48,
                          fontFamily: 'monospace',
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 20),
                      ValueListenableBuilder<int>(
                        valueListenable: game.scoreNotifier,
                        builder: (context, score, child) {
                          return Text(
                            'Final Score: $score',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.5,
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 40),
                      ElevatedButton(
                        onPressed: () {
                          game.reset();
                        },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 40,
                            vertical: 20,
                          ),
                        ),
                        child: const Text(
                          'RESTART',
                          style: TextStyle(fontSize: 24),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Subtle CRT scanlines over the playfield.
class _Scanlines extends CustomPainter {
  const _Scanlines();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black.withValues(alpha: 0.10);
    for (double y = 0; y < size.height; y += 4) {
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, 1.6), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
