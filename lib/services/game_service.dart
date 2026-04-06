import 'dart:math';

import '../config/app_config.dart';
import '../models/domino.dart';
import '../models/game.dart';
import '../models/player.dart';

/// Core game logic service for managing domino game state.
class GameService {
  final Random _random = Random();

  /// Creates a new game with the given players and mode.
  Game createGame({
    required List<Player> players,
    required GameMode mode,
    required String gameId,
    String? inviteCode,
  }) {
    final tiles = generateStandardSet()..shuffle(_random);
    final handSize = AppConfig.initialHandSize;

    final List<Player> updatedPlayers = [];
    int tileIndex = 0;

    for (int i = 0; i < players.length; i++) {
      final hand = tiles.sublist(tileIndex, tileIndex + handSize);
      tileIndex += handSize;
      updatedPlayers.add(players[i].copyWith(
        hand: hand,
        isCurrentTurn: i == 0,
      ));
    }

    final boneyard = tiles.sublist(tileIndex);

    return Game(
      id: gameId,
      mode: mode,
      status: GameStatus.inProgress,
      players: updatedPlayers,
      boneyard: boneyard,
      currentPlayerIndex: 0,
      createdAt: DateTime.now(),
      inviteCode: inviteCode,
    );
  }

  /// Returns the first move player index (player with the highest double).
  int getFirstPlayerIndex(List<Player> players) {
    int bestPlayerIndex = 0;
    int bestDouble = -1;

    for (int i = 0; i < players.length; i++) {
      for (final tile in players[i].hand) {
        if (tile.isDouble && tile.left > bestDouble) {
          bestDouble = tile.left;
          bestPlayerIndex = i;
        }
      }
    }

    return bestPlayerIndex;
  }

  /// Places a tile on the board for the current player.
  /// Returns updated game state, or null if the move is invalid.
  Game? placeTile(
    Game game,
    DominoTile tile, {
    required bool atStart,
  }) {
    final currentPlayer = game.currentPlayer;

    // Validate the tile is in the player's hand
    if (!currentPlayer.hand.contains(tile)) return null;

    // Validate the move is legal
    if (!game.board.isEmpty) {
      final value = atStart ? game.board.leftEnd : game.board.rightEnd;
      if (!tile.matches(value)) return null;
    }

    // Update the board
    final newBoard = game.board.placeTile(tile, atStart: atStart);

    // Remove tile from player's hand
    final newHand = List<DominoTile>.from(currentPlayer.hand)..remove(tile);
    final updatedPlayer = currentPlayer.copyWith(hand: newHand);

    final updatedPlayers = List<Player>.from(game.players);
    updatedPlayers[game.currentPlayerIndex] = updatedPlayer;

    // Record move in history
    final moveDesc =
        '${currentPlayer.name} placed $tile ${atStart ? "at start" : "at end"}';
    final newHistory = List<String>.from(game.moveHistory)..add(moveDesc);

    // Check if player won (empty hand)
    if (newHand.isEmpty) {
      final scores = _calculateScores(updatedPlayers, updatedPlayers);
      return game.copyWith(
        status: GameStatus.finished,
        players: updatedPlayers,
        board: newBoard,
        winnerId: currentPlayer.id,
        finishedAt: DateTime.now(),
        scores: scores,
        moveHistory: newHistory,
      );
    }

    // Advance to next player
    final nextIndex = game.nextPlayerIndex;
    final playersWithTurn = _updateCurrentTurn(updatedPlayers, nextIndex);

    return game.copyWith(
      players: playersWithTurn,
      board: newBoard,
      currentPlayerIndex: nextIndex,
      moveHistory: newHistory,
    );
  }

  /// Draw a tile from the boneyard for the current player.
  /// Returns updated game state, or null if the boneyard is empty.
  Game? drawFromBoneyard(Game game) {
    if (game.boneyard.isEmpty) return null;

    final newBoneyard = List<DominoTile>.from(game.boneyard);
    final drawnTile = newBoneyard.removeLast();

    final currentPlayer = game.currentPlayer;
    final newHand = List<DominoTile>.from(currentPlayer.hand)..add(drawnTile);
    final updatedPlayer = currentPlayer.copyWith(hand: newHand, hasPassed: false);

    final updatedPlayers = List<Player>.from(game.players);
    updatedPlayers[game.currentPlayerIndex] = updatedPlayer;

    return game.copyWith(
      players: updatedPlayers,
      boneyard: newBoneyard,
    );
  }

  /// Pass the current player's turn.
  Game passTurn(Game game) {
    final updatedPlayers = List<Player>.from(game.players);
    updatedPlayers[game.currentPlayerIndex] =
        game.currentPlayer.copyWith(hasPassed: true);

    // Check if all players have passed (blocked game)
    final allPassed = updatedPlayers.every((p) => p.hasPassed);
    if (allPassed) {
      return _resolveBlockedGame(game.copyWith(players: updatedPlayers));
    }

    final nextIndex = game.nextPlayerIndex;
    final playersWithTurn = _updateCurrentTurn(updatedPlayers, nextIndex);

    return game.copyWith(
      players: playersWithTurn,
      currentPlayerIndex: nextIndex,
    );
  }

  /// Returns a list of valid moves for the current player.
  List<({DominoTile tile, bool atStart})> getValidMoves(Game game) {
    final moves = <({DominoTile tile, bool atStart})>[];
    final hand = game.currentPlayer.hand;

    if (game.board.isEmpty) {
      for (final tile in hand) {
        moves.add((tile: tile, atStart: false));
      }
      return moves;
    }

    for (final tile in hand) {
      if (tile.matches(game.board.leftEnd)) {
        moves.add((tile: tile, atStart: true));
      }
      if (tile.matches(game.board.rightEnd)) {
        moves.add((tile: tile, atStart: false));
      }
    }

    return moves;
  }

  /// Checks if the current player can draw from boneyard.
  bool canDrawFromBoneyard(Game game) {
    return game.boneyard.isNotEmpty &&
        getValidMoves(game).isEmpty;
  }

  /// Checks if the current player must pass.
  bool mustPass(Game game) {
    return getValidMoves(game).isEmpty && game.boneyard.isEmpty;
  }

  // ─── Private helpers ─────────────────────────────────────────────

  List<Player> _updateCurrentTurn(List<Player> players, int currentIndex) {
    return players
        .asMap()
        .entries
        .map((e) => e.value.copyWith(isCurrentTurn: e.key == currentIndex))
        .toList();
  }

  Game _resolveBlockedGame(Game game) {
    // Player with the lowest pip count wins
    Player winner = game.players.first;
    for (final player in game.players) {
      if (player.handPipCount < winner.handPipCount) {
        winner = player;
      }
    }

    final scores = _calculateScores(game.players, game.players);

    return game.copyWith(
      status: GameStatus.finished,
      winnerId: winner.id,
      finishedAt: DateTime.now(),
      scores: scores,
    );
  }

  Map<String, int> _calculateScores(
    List<Player> players,
    List<Player> allPlayers,
  ) {
    final scores = <String, int>{};
    for (final player in allPlayers) {
      // Score is the sum of all remaining pips of opponents
      int score = 0;
      for (final opponent in allPlayers) {
        if (opponent.id != player.id) {
          score += opponent.handPipCount;
        }
      }
      scores[player.id] = score;
    }
    return scores;
  }
}
