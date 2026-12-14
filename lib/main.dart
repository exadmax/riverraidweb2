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
          Positioned(
            top: 40,
            left: 20,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                borderRadius: BorderRadius.circular(8),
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
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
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
                          fontWeight: FontWeight.bold,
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
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          SizedBox(
                            width: 150,
                            child: LinearProgressIndicator(
                              value: (fuel / 100).clamp(0, 1),
                              minHeight: 8,
                              backgroundColor: Colors.white24,
                              color: low
                                  ? Colors.redAccent
                                  : (fuel < 50
                                      ? Colors.amber
                                      : Colors.lightGreenAccent),
                            ),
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
                          fontWeight: FontWeight.bold,
                        ),
                      );
                    },
                  ),
                  ValueListenableBuilder<int>(
                    valueListenable: game.livesNotifier,
                    builder: (context, lives, child) {
                      return Text(
                        'Lives: $lives',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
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
                color: Colors.black.withOpacity(0.7),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Text(
                        'RIVER RAID',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 16),
                      Text(
                        'PRESS ENTER/SPACE OR TAP TO START\nArrows/WASD move · Space fire · P pause\nDrag to steer on touch',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 18,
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
                    backgroundColor: Colors.black.withOpacity(0.5),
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
                color: Colors.black.withOpacity(0.6),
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
                color: Colors.black.withOpacity(0.7),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'GAME OVER',
                        style: TextStyle(
                          color: Colors.red,
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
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
                              fontWeight: FontWeight.bold,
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
