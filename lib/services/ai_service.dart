import 'dart:math';

import '../models/domino.dart';
import '../models/game.dart';
import '../models/player.dart';

/// AI service implementing different difficulty strategies for the domino AI.
class AiService {
  final Random _random = Random();

  /// Returns the best move for the AI player based on difficulty.
  ({DominoTile tile, bool atStart})? getBestMove(
    Game game,
    List<({DominoTile tile, bool atStart})> validMoves,
  ) {
    if (validMoves.isEmpty) return null;

    final aiPlayer = game.currentPlayer;
    final difficulty = aiPlayer.aiDifficulty ?? AiDifficulty.medium;

    return switch (difficulty) {
      AiDifficulty.easy => _easyMove(validMoves),
      AiDifficulty.medium => _mediumMove(validMoves, game),
      AiDifficulty.hard => _hardMove(validMoves, game),
    };
  }

  // ─── Easy: random move ───────────────────────────────────────────

  ({DominoTile tile, bool atStart}) _easyMove(
    List<({DominoTile tile, bool atStart})> moves,
  ) {
    return moves[_random.nextInt(moves.length)];
  }

  // ─── Medium: prefer doubles and high-value tiles ─────────────────

  ({DominoTile tile, bool atStart}) _mediumMove(
    List<({DominoTile tile, bool atStart})> moves,
    Game game,
  ) {
    // First try to play doubles
    final doubles = moves.where((m) => m.tile.isDouble).toList();
    if (doubles.isNotEmpty) return doubles.first;

    // Play the highest value tile
    moves.sort((a, b) => b.tile.totalPips.compareTo(a.tile.totalPips));
    return moves.first;
  }

  // ─── Hard: strategic decision based on board state ───────────────

  ({DominoTile tile, bool atStart}) _hardMove(
    List<({DominoTile tile, bool atStart})> moves,
    Game game,
  ) {
    // Score each move
    final scored = moves.map((move) {
      final score = _scoreMoveHard(move, game);
      return (move: move, score: score);
    }).toList();

    scored.sort((a, b) => b.score.compareTo(a.score));
    return scored.first.move;
  }

  int _scoreMoveHard(
    ({DominoTile tile, bool atStart}) move,
    Game game,
  ) {
    int score = move.tile.totalPips; // Base: higher value is better to play

    // Bonus for playing doubles
    if (move.tile.isDouble) score += 10;

    // Check if this blocks opponents
    final newBoard = game.board.placeTile(move.tile, atStart: move.atStart);
    final newLeftEnd = newBoard.leftEnd;
    final newRightEnd = newBoard.rightEnd;

    // Count how many tiles opponents can play after this move
    for (final player in game.players) {
      if (player.id == game.currentPlayer.id) continue;
      final opponentCanPlay = player.hand.any(
        (t) => t.matches(newLeftEnd) || t.matches(newRightEnd),
      );
      if (!opponentCanPlay) score += 20; // Big bonus for blocking opponents
    }

    // Prefer moves that leave us with more flexible remaining tiles
    final remainingHand = List<DominoTile>.from(game.currentPlayer.hand)
      ..remove(move.tile);
    for (final tile in remainingHand) {
      if (tile.matches(newLeftEnd) || tile.matches(newRightEnd)) {
        score += 2; // Bonus for future playability
      }
    }

    return score;
  }

  /// Determines if the AI should draw from the boneyard.
  bool shouldDraw(Game game) {
    // Always draw if possible and no valid moves
    return game.boneyard.isNotEmpty;
  }
}
