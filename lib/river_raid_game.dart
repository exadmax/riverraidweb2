import 'dart:async';
import 'dart:math';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'components/player.dart';
import 'components/enemy.dart';
import 'components/terrain.dart';
import 'components/fuel_depot.dart';
import 'components/bridge.dart';
import 'components/bullet.dart';
import 'components/effects.dart';
import 'components/water_background.dart';
import 'game_balance.dart';
import 'top_score_store.dart';

enum GamePhase { start, running, paused, gameOver }

class RiverRaidGame extends FlameGame
    with KeyboardEvents, TapCallbacks, DragCallbacks, HasCollisionDetection {
  late Player player;
  final Random random = Random();

  final ValueNotifier<int> scoreNotifier = ValueNotifier<int>(0);
  final ValueNotifier<double> fuelNotifier = ValueNotifier<double>(100);
  final ValueNotifier<int> livesNotifier = ValueNotifier<int>(3);
  final ValueNotifier<int> levelNotifier = ValueNotifier<int>(1);
  final TopScoreStore topScoreStore = TopScoreStore();
  late final ValueNotifier<int> topScoreNotifier =
      topScoreStore.topScoreNotifier;
  final ValueNotifier<GamePhase> gamePhaseNotifier =
      ValueNotifier<GamePhase>(GamePhase.start);

  double gameSpeed = GameBalance.baseSpeed;
  double _elapsed = 0;
  double enemySpawnTimer = 0;
  double fuelDepotSpawnTimer = 0;
  double bridgeSpawnTimer = 0;

  static const double fuelDepotSpawnInterval = 9.0;
  static const double bridgeSpawnInterval = 14.0;

  double _hitInvulnerableTimer = 0;
  bool get isPlayerInvulnerable => _hitInvulnerableTimer > 0;
  int _nextLifeScore = 10000;

  // Smooth river channel: bank widths random-walk in small steps, always
  // leaving a navigable channel, instead of jumping every segment.
  double _leftBank = 70;
  double _rightBank = 70;
  double _terrainDistance = 0;
  int _terrainSeed = 0;
  final Set<LogicalKeyboardKey> _keysHeld = {};
  bool _dragging = false;

  @override
  Color backgroundColor() => const Color(0xFF0D47A1);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    add(WaterBackground()..priority = -10);
    player = Player()
      ..position = Vector2(size.x / 2, size.y * 0.8)
      ..priority = 10;
    add(player);
    _fillTerrain();
    pauseEngine();
  }

  int get level => GameBalance.levelForElapsed(_elapsed);

  @override
  void update(double dt) {
    super.update(dt);
    if (gamePhaseNotifier.value != GamePhase.running) return;

    _elapsed += dt;
    gameSpeed = GameBalance.speedForElapsed(_elapsed);
    if (level != levelNotifier.value) levelNotifier.value = level;

    if (_hitInvulnerableTimer > 0) {
      _hitInvulnerableTimer = max(0, _hitInvulnerableTimer - dt);
    }

    // Held space = continuous fire (cooldown lives in Player).
    if (_keysHeld.contains(LogicalKeyboardKey.space) || _dragging) {
      player.shoot();
    }

    player.fuel -= GameBalance.fuelBurnPerSecond(gameSpeed) * dt;
    // Gradual refuel while overlapping a depot (classic behaviour).
    for (final depot in children.whereType<FuelDepot>()) {
      if ((depot.position - player.position).length < 52) {
        player.fuel = min(100, player.fuel + 38 * dt);
      }
    }
    fuelNotifier.value = player.fuel.clamp(0, 100);
    if (player.fuel <= 0) {
      _loseLife();
      return;
    }

    enemySpawnTimer += dt;
    if (enemySpawnTimer >= GameBalance.enemyIntervalForLevel(level)) {
      enemySpawnTimer = 0;
      _spawnEnemy();
    }

    fuelDepotSpawnTimer += dt;
    // Spawn fuel sooner when the tank is low, so runs rarely starve unfairly.
    final fuelInterval =
        player.fuel < 35 ? fuelDepotSpawnInterval * 0.55 : fuelDepotSpawnInterval;
    if (fuelDepotSpawnTimer >= fuelInterval) {
      fuelDepotSpawnTimer = 0;
      _spawnFuelDepot();
    }

    // Terrain spawns by distance travelled, so segments tile seamlessly
    // at any speed.
    _terrainDistance += gameSpeed * dt;
    if (_terrainDistance >= Terrain.terrainHeight) {
      _terrainDistance -= Terrain.terrainHeight;
      _spawnTerrainSegment(-Terrain.terrainHeight + _terrainDistance);
    }

    bridgeSpawnTimer += dt;
    if (bridgeSpawnTimer >= bridgeSpawnInterval) {
      bridgeSpawnTimer = 0;
      if (random.nextDouble() > 0.35) _spawnBridge();
    }
  }

  double get _channelLeft => _leftBank;
  double get _channelRight => size.x - _rightBank;

  double _randomChannelX(double margin) {
    final lo = _channelLeft + margin;
    final hi = max(lo + 1, _channelRight - margin);
    return lo + random.nextDouble() * (hi - lo);
  }

  void _spawnEnemy() {
    // Occasional pair from mid-game, never a wall.
    final count = (level >= 3 && random.nextDouble() < 0.3) ? 2 : 1;
    for (var i = 0; i < count; i++) {
      add(Enemy.random(gameSpeed: gameSpeed, random: random, level: level)
        ..position = Vector2(_randomChannelX(30), -50 - i * 70));
    }
  }

  void _spawnFuelDepot() {
    add(FuelDepot(gameSpeed: gameSpeed)
      ..position = Vector2(_randomChannelX(40), -50));
  }

  void _stepBanks() {
    final maxBank = size.x * 0.30;
    _leftBank = (_leftBank + (random.nextDouble() - 0.5) * 26).clamp(36, maxBank);
    _rightBank =
        (_rightBank + (random.nextDouble() - 0.5) * 26).clamp(36, maxBank);
  }

  void _spawnTerrainSegment(double y) {
    _stepBanks();
    _terrainSeed++;
    add(Terrain(
        width: _leftBank, gameSpeed: gameSpeed, isLeft: true, seed: _terrainSeed)
      ..position = Vector2(0, y)
      ..priority = -5);
    add(Terrain(
        width: _rightBank,
        gameSpeed: gameSpeed,
        isLeft: false,
        seed: _terrainSeed)
      ..position = Vector2(size.x - _rightBank, y)
      ..priority = -5);
  }

  void _fillTerrain() {
    _leftBank = size.x * 0.16;
    _rightBank = size.x * 0.16;
    for (double y = -Terrain.terrainHeight;
        y < size.y + Terrain.terrainHeight;
        y += Terrain.terrainHeight) {
      _spawnTerrainSegment(y);
    }
  }

  void _spawnBridge() {
    final width = _channelRight - _channelLeft;
    add(Bridge(gameSpeed: gameSpeed, width: width)
      ..position = Vector2(_channelLeft, -60));
  }

  void addScore(int points) {
    scoreNotifier.value += points;
    topScoreStore.registerScore(scoreNotifier.value);
    while (scoreNotifier.value >= _nextLifeScore) {
      livesNotifier.value += 1;
      _nextLifeScore += 10000;
      add(FloatingScore('EXTRA LIFE')
        ..position = player.position + Vector2(0, -40));
    }
  }

  void refuel(double amount) {
    player.fuel = (player.fuel + amount).clamp(0, 100);
    fuelNotifier.value = player.fuel;
  }

  void _triggerGameOver() {
    add(Explosion(color: Colors.greenAccent, count: 36)
      ..position = player.position.clone());
    gamePhaseNotifier.value = GamePhase.gameOver;
    pauseEngine();
  }

  void _resetObjects() {
    for (final c in children.where(
        (c) => c is Enemy || c is FuelDepot || c is Terrain || c is Bridge || c is Bullet)) {
      c.removeFromParent();
    }
  }

  void _resetAfterHit() {
    player.fuel = 100;
    fuelNotifier.value = 100;
    player.position = Vector2(size.x / 2, size.y * 0.8);
    _resetObjects();
    _fillTerrain();
  }

  void _loseLife() {
    if (gamePhaseNotifier.value != GamePhase.running) return;
    if (_hitInvulnerableTimer > 0) return;
    add(Explosion(color: Colors.greenAccent, count: 30)
      ..position = player.position.clone());
    livesNotifier.value -= 1;
    if (livesNotifier.value <= 0) {
      _triggerGameOver();
      return;
    }
    _hitInvulnerableTimer = 2.0;
    _resetAfterHit();
  }

  void startGame() {
    if (gamePhaseNotifier.value == GamePhase.running) return;
    reset();
  }

  void togglePause() {
    final phase = gamePhaseNotifier.value;
    if (phase == GamePhase.running) {
      gamePhaseNotifier.value = GamePhase.paused;
      pauseEngine();
    } else if (phase == GamePhase.paused) {
      gamePhaseNotifier.value = GamePhase.running;
      resumeEngine();
    }
  }

  void reset() {
    scoreNotifier.value = 0;
    _nextLifeScore = 10000;
    livesNotifier.value = 3;
    levelNotifier.value = 1;
    _elapsed = 0;
    player.fuel = 100;
    fuelNotifier.value = 100;
    gameSpeed = GameBalance.baseSpeed;
    enemySpawnTimer = 0;
    fuelDepotSpawnTimer = 0;
    bridgeSpawnTimer = 0;
    _terrainDistance = 0;
    _hitInvulnerableTimer = 0;
    _keysHeld.clear();
    _dragging = false;
    player.moveLeft = player.moveRight = player.moveUp = player.moveDown = false;
    _resetObjects();
    _fillTerrain();
    player.position = Vector2(size.x / 2, size.y * 0.8);
    gamePhaseNotifier.value = GamePhase.running;
    resumeEngine();
  }

  void handlePlayerCollision(PositionComponent other) {
    // Fuel depots refuel gradually in update(); flying over one is safe.
    if (other is FuelDepot) return;
    if (other is Enemy || other is Terrain || other is Bridge) {
      _loseLife();
    }
  }

  @override
  KeyEventResult onKeyEvent(
    KeyEvent event,
    Set<LogicalKeyboardKey> keysPressed,
  ) {
    _keysHeld
      ..clear()
      ..addAll(keysPressed);
    final phase = gamePhaseNotifier.value;

    if (event is KeyDownEvent &&
        (keysPressed.contains(LogicalKeyboardKey.keyP) ||
            keysPressed.contains(LogicalKeyboardKey.escape))) {
      if (phase == GamePhase.running || phase == GamePhase.paused) {
        togglePause();
        return KeyEventResult.handled;
      }
    }

    if (phase == GamePhase.start || phase == GamePhase.gameOver) {
      if (keysPressed.contains(LogicalKeyboardKey.enter) ||
          keysPressed.contains(LogicalKeyboardKey.space)) {
        startGame();
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }
    if (phase == GamePhase.paused) return KeyEventResult.handled;

    player.moveLeft = keysPressed.contains(LogicalKeyboardKey.arrowLeft) ||
        keysPressed.contains(LogicalKeyboardKey.keyA);
    player.moveRight = keysPressed.contains(LogicalKeyboardKey.arrowRight) ||
        keysPressed.contains(LogicalKeyboardKey.keyD);
    player.moveUp = keysPressed.contains(LogicalKeyboardKey.arrowUp) ||
        keysPressed.contains(LogicalKeyboardKey.keyW);
    player.moveDown = keysPressed.contains(LogicalKeyboardKey.arrowDown) ||
        keysPressed.contains(LogicalKeyboardKey.keyS);
    return KeyEventResult.handled;
  }

  @override
  void onTapDown(TapDownEvent event) {
    final phase = gamePhaseNotifier.value;
    if (phase == GamePhase.start || phase == GamePhase.gameOver) {
      startGame();
      return;
    }
    if (phase == GamePhase.paused) {
      togglePause();
      return;
    }
    player.shoot();
  }

  // Drag to steer (touch/mouse): jet follows the pointer with an offset so
  // the finger does not cover it; firing is automatic while dragging.
  @override
  void onDragStart(DragStartEvent event) {
    super.onDragStart(event);
    if (gamePhaseNotifier.value == GamePhase.running) _dragging = true;
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    if (!_dragging) return;
    final target = event.canvasEndPosition + Vector2(0, -56);
    player.position = Vector2(
      target.x.clamp(Player.playerSize / 2, size.x - Player.playerSize / 2),
      target.y.clamp(Player.playerSize / 2, size.y - Player.playerSize / 2),
    );
  }

  @override
  void onDragEnd(DragEndEvent event) {
    super.onDragEnd(event);
    _dragging = false;
  }

  @override
  void onDragCancel(DragCancelEvent event) {
    super.onDragCancel(event);
    _dragging = false;
  }
}
