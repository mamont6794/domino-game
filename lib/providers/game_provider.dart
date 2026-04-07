import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../config/app_config.dart';
import '../models/domino.dart';
import '../models/game.dart';
import '../models/player.dart';
import '../services/ai_service.dart';
import '../services/firebase_service.dart';
import '../services/game_service.dart';

enum GameProviderState {
  idle,
  loading,
  inGame,
  waitingForOpponent,
  finished,
  error,
}

/// Provider managing the active game state.
class GameProvider extends ChangeNotifier {
  final GameService _gameService = GameService();
  final AiService _aiService = AiService();
  final FirebaseService _firebaseService = FirebaseService();
  final Uuid _uuid = const Uuid();

  GameProviderState _state = GameProviderState.idle;
  Game? _game;
  String? _errorMessage;
  StreamSubscription<Game?>? _gameSubscription;
  bool _isProcessingAiMove = false;

  GameProviderState get state => _state;
  Game? get game => _game;
  String? get errorMessage => _errorMessage;
  bool get isInGame => _state == GameProviderState.inGame;
  bool get isFinished => _state == GameProviderState.finished;

  // ─── Game creation ───────────────────────────────────────────────

  Future<void> startSinglePlayerGame({
    required String playerId,
    required String playerName,
    String? playerAvatar,
    AiDifficulty difficulty = AiDifficulty.medium,
    int aiCount = 1,
  }) async {
    _setState(GameProviderState.loading);

    final humanPlayer = Player.createHuman(
      id: playerId,
      name: playerName,
      avatarUrl: playerAvatar,
    );

    final aiPlayers = List.generate(
      aiCount,
      (i) => Player.createAI(
        name: 'Комп\'ютер ${aiCount > 1 ? (i + 1).toString() : ""}',
        difficulty: difficulty,
      ),
    );

    final players = [humanPlayer, ...aiPlayers];
    final gameId = _uuid.v4();

    _game = _gameService.createGame(
      players: players,
      mode: GameMode.singlePlayer,
      gameId: gameId,
    );

    // Set starting player to the one with the highest double
    final firstPlayerIndex = _gameService.getFirstPlayerIndex(_game!.players);
    final newPlayers = _game!.players
        .asMap()
        .entries
        .map((e) => e.value.copyWith(isCurrentTurn: e.key == firstPlayerIndex))
        .toList();

    _game = _game!.copyWith(
      players: newPlayers,
      currentPlayerIndex: firstPlayerIndex,
    );

    _setState(GameProviderState.inGame);

    // Process AI move if AI goes first
    if (_game!.currentPlayer.isAI) {
      await _processAiMoveWithDelay();
    }
  }

  Future<void> startOnlineGame({
    required String playerId,
    required String playerName,
    String? playerAvatar,
    String? opponentId,
  }) async {
    _setState(GameProviderState.loading);

    final humanPlayer = Player.createHuman(
      id: playerId,
      name: playerName,
      avatarUrl: playerAvatar,
    );

    final gameId = _uuid.v4();
    final inviteCode = _generateInviteCode();

    _game = _gameService.createGame(
      players: [humanPlayer],
      mode: GameMode.onlineMultiplayer,
      gameId: gameId,
      inviteCode: inviteCode,
    );

    await _firebaseService.createActiveGame(_game!);
    _listenToOnlineGame(gameId);

    _setState(GameProviderState.waitingForOpponent);
  }

  Future<void> joinOnlineGame({
    required String gameId,
    required String playerId,
    required String playerName,
    String? playerAvatar,
  }) async {
    _setState(GameProviderState.loading);

    final game = await _firebaseService.getGame(gameId);
    if (game == null) {
      _errorMessage = 'Гру не знайдено';
      _setState(GameProviderState.error);
      return;
    }

    final joiningPlayer = Player.createHuman(
      id: playerId,
      name: playerName,
      avatarUrl: playerAvatar,
    );

    final updatedPlayers = [...game.players, joiningPlayer];
    final updatedGame = game.copyWith(
      players: updatedPlayers,
      status: GameStatus.inProgress,
    );

    await _firebaseService.updateActiveGame(updatedGame);
    _listenToOnlineGame(gameId);
    _setState(GameProviderState.inGame);
  }

  // ─── Game actions ────────────────────────────────────────────────

  Future<void> placeTile(DominoTile tile, {required bool atStart}) async {
    if (_game == null) return;

    final updatedGame = _gameService.placeTile(_game!, tile, atStart: atStart);
    if (updatedGame == null) return;

    _game = updatedGame;

    if (_game!.isFinished) {
      _setState(GameProviderState.finished);
      await _saveFinishedGame();
    } else {
      notifyListeners();
      await _syncOnlineGame();
      await _processAiMoveIfNeeded();
    }
  }

  Future<void> drawFromBoneyard() async {
    if (_game == null) return;

    final updatedGame = _gameService.drawFromBoneyard(_game!);
    if (updatedGame == null) return;

    _game = updatedGame;
    notifyListeners();
    await _syncOnlineGame();

    // Check if player can play after drawing
    final validMoves = _gameService.getValidMoves(_game!);
    if (validMoves.isEmpty && _gameService.mustPass(_game!)) {
      await passTurn();
    }
  }

  Future<void> passTurn() async {
    if (_game == null) return;

    _game = _gameService.passTurn(_game!);

    if (_game!.isFinished) {
      _setState(GameProviderState.finished);
      await _saveFinishedGame();
    } else {
      notifyListeners();
      await _syncOnlineGame();
      await _processAiMoveIfNeeded();
    }
  }

  List<({DominoTile tile, bool atStart})> getValidMoves() {
    if (_game == null) return [];
    return _gameService.getValidMoves(_game!);
  }

  bool canDraw() {
    if (_game == null) return false;
    return _gameService.canDrawFromBoneyard(_game!);
  }

  bool mustPass() {
    if (_game == null) return false;
    return _gameService.mustPass(_game!);
  }

  void resetGame() {
    _gameSubscription?.cancel();
    _game = null;
    _setState(GameProviderState.idle);
  }

  // ─── Private helpers ─────────────────────────────────────────────

  Future<void> _processAiMoveIfNeeded() async {
    if (_game == null || _isProcessingAiMove) return;
    if (!_game!.currentPlayer.isAI) return;
    await _processAiMoveWithDelay();
  }

  Future<void> _processAiMoveWithDelay() async {
    if (_isProcessingAiMove) return;
    _isProcessingAiMove = true;

    await Future.delayed(
      const Duration(milliseconds: AppConfig.aiThinkingDelayMs),
    );

    if (_game == null) {
      _isProcessingAiMove = false;
      return;
    }

    await _processAiTurn();
    _isProcessingAiMove = false;
  }

  Future<void> _processAiTurn() async {
    if (_game == null || !_game!.currentPlayer.isAI) return;

    // Keep processing while it's AI's turn
    while (_game != null &&
        _game!.currentPlayer.isAI &&
        !_game!.isFinished) {
      final validMoves = _gameService.getValidMoves(_game!);

      if (validMoves.isNotEmpty) {
        final move = _aiService.getBestMove(_game!, validMoves);
        if (move != null) {
          final updatedGame = _gameService.placeTile(
            _game!,
            move.tile,
            atStart: move.atStart,
          );
          if (updatedGame != null) {
            _game = updatedGame;
            notifyListeners();
          }
        }
        break;
      } else if (_gameService.canDrawFromBoneyard(_game!)) {
        final updatedGame = _gameService.drawFromBoneyard(_game!);
        if (updatedGame != null) {
          _game = updatedGame;
          notifyListeners();
          await Future.delayed(const Duration(milliseconds: 300));
        } else {
          break;
        }
      } else {
        _game = _gameService.passTurn(_game!);
        notifyListeners();
        break;
      }
    }

    if (_game != null && _game!.isFinished) {
      _setState(GameProviderState.finished);
      await _saveFinishedGame();
    }
  }

  Future<void> _syncOnlineGame() async {
    if (_game?.mode == GameMode.onlineMultiplayer && _game != null) {
      await _firebaseService.updateActiveGame(_game!);
    }
  }

  void _listenToOnlineGame(String gameId) {
    _gameSubscription?.cancel();
    _gameSubscription = _firebaseService.activeGameStream(gameId).listen(
      (game) {
        if (game != null) {
          _game = game;
          if (game.isFinished) {
            _setState(GameProviderState.finished);
          } else {
            notifyListeners();
          }
        }
      },
    );
  }

  Future<void> _saveFinishedGame() async {
    if (_game != null) {
      await _firebaseService.saveGame(_game!);
      if (_game!.mode == GameMode.onlineMultiplayer) {
        await _firebaseService.removeActiveGame(_game!.id);
      }
    }
  }

  String _generateInviteCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = Random.secure();
    return List.generate(6, (_) => chars[random.nextInt(chars.length)]).join();
  }

  void _setState(GameProviderState newState) {
    _state = newState;
    notifyListeners();
  }

  @override
  void dispose() {
    _gameSubscription?.cancel();
    super.dispose();
  }
}
