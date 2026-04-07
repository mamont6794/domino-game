import 'dart:math';

import '../models/domino.dart';
import '../models/game.dart';

/// Utility helper functions.
class AppHelpers {
  static final Random _random = Random();

  /// Generates a random invite code of the given length.
  static String generateInviteCode({int length = 6}) {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    return List.generate(length, (_) => chars[_random.nextInt(chars.length)]).join();
  }

  /// Formats a duration to a human-readable string.
  static String formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '${hours}г ${minutes}хв';
    } else if (minutes > 0) {
      return '${minutes}хв ${seconds}с';
    } else {
      return '${seconds}с';
    }
  }

  /// Formats a DateTime to a display string.
  static String formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }

  /// Formats a DateTime to show relative time.
  static String timeAgo(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inSeconds < 60) return 'щойно';
    if (diff.inMinutes < 60) return '${diff.inMinutes} хв тому';
    if (diff.inHours < 24) return '${diff.inHours} год тому';
    if (diff.inDays < 7) return '${diff.inDays} дн тому';
    return formatDate(date);
  }

  /// Calculates rating change based on game result.
  static int calculateRatingChange({
    required int myRating,
    required int opponentRating,
    required bool won,
  }) {
    final expectedScore = 1 / (1 + pow(10, (opponentRating - myRating) / 400));
    final actualScore = won ? 1.0 : 0.0;
    const k = 32;
    return (k * (actualScore - expectedScore)).round();
  }

  /// Returns a summary string for a game result.
  static String getGameResultSummary(Game game, String playerId) {
    if (!game.isFinished) return 'В процесі';
    if (game.winnerId == playerId) return 'Перемога';
    return 'Поразка';
  }

  /// Validates an email address format.
  static bool isValidEmail(String email) {
    return RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
        .hasMatch(email);
  }

  /// Returns the pip dots layout for rendering.
  static List<List<int>> getPipPositions(int pips) {
    return switch (pips) {
      0 => [],
      1 => [
          [1, 1]
        ],
      2 => [
          [0, 0],
          [2, 2]
        ],
      3 => [
          [0, 0],
          [1, 1],
          [2, 2]
        ],
      4 => [
          [0, 0],
          [0, 2],
          [2, 0],
          [2, 2]
        ],
      5 => [
          [0, 0],
          [0, 2],
          [1, 1],
          [2, 0],
          [2, 2]
        ],
      6 => [
          [0, 0],
          [0, 2],
          [1, 0],
          [1, 2],
          [2, 0],
          [2, 2]
        ],
      _ => [],
    };
  }
}
