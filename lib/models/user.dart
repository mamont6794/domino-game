import 'package:equatable/equatable.dart';

/// Represents a user's game statistics.
class GameStats extends Equatable {
  final int totalGames;
  final int wins;
  final int losses;
  final int draws;
  final int totalScore;
  final int highScore;
  final int currentStreak;
  final int bestStreak;

  const GameStats({
    this.totalGames = 0,
    this.wins = 0,
    this.losses = 0,
    this.draws = 0,
    this.totalScore = 0,
    this.highScore = 0,
    this.currentStreak = 0,
    this.bestStreak = 0,
  });

  double get winRate => totalGames > 0 ? wins / totalGames : 0.0;
  double get averageScore => totalGames > 0 ? totalScore / totalGames : 0.0;

  GameStats copyWith({
    int? totalGames,
    int? wins,
    int? losses,
    int? draws,
    int? totalScore,
    int? highScore,
    int? currentStreak,
    int? bestStreak,
  }) {
    return GameStats(
      totalGames: totalGames ?? this.totalGames,
      wins: wins ?? this.wins,
      losses: losses ?? this.losses,
      draws: draws ?? this.draws,
      totalScore: totalScore ?? this.totalScore,
      highScore: highScore ?? this.highScore,
      currentStreak: currentStreak ?? this.currentStreak,
      bestStreak: bestStreak ?? this.bestStreak,
    );
  }

  factory GameStats.fromJson(Map<String, dynamic> json) {
    return GameStats(
      totalGames: json['totalGames'] as int? ?? 0,
      wins: json['wins'] as int? ?? 0,
      losses: json['losses'] as int? ?? 0,
      draws: json['draws'] as int? ?? 0,
      totalScore: json['totalScore'] as int? ?? 0,
      highScore: json['highScore'] as int? ?? 0,
      currentStreak: json['currentStreak'] as int? ?? 0,
      bestStreak: json['bestStreak'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'totalGames': totalGames,
        'wins': wins,
        'losses': losses,
        'draws': draws,
        'totalScore': totalScore,
        'highScore': highScore,
        'currentStreak': currentStreak,
        'bestStreak': bestStreak,
      };

  @override
  List<Object?> get props => [
        totalGames,
        wins,
        losses,
        draws,
        totalScore,
        highScore,
        currentStreak,
        bestStreak,
      ];
}

/// Achievement types available in the game.
enum AchievementType {
  firstWin,
  tenWins,
  fiftyWins,
  hundredWins,
  winStreak5,
  winStreak10,
  perfectGame,
  playedFirstGame,
  playedTenGames,
  playedHundredGames,
}

/// Represents a user achievement/trophy.
class Achievement extends Equatable {
  final AchievementType type;
  final DateTime unlockedAt;

  const Achievement({
    required this.type,
    required this.unlockedAt,
  });

  String get id => type.name;

  factory Achievement.fromJson(Map<String, dynamic> json) {
    return Achievement(
      type: AchievementType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => AchievementType.playedFirstGame,
      ),
      unlockedAt: DateTime.parse(json['unlockedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'type': type.name,
        'unlockedAt': unlockedAt.toIso8601String(),
      };

  @override
  List<Object?> get props => [type, unlockedAt];
}

/// Represents an app user profile.
class AppUser extends Equatable {
  final String uid;
  final String displayName;
  final String email;
  final String? photoUrl;
  final int rating;
  final GameStats stats;
  final List<Achievement> achievements;
  final List<String> friendIds;
  final DateTime createdAt;
  final DateTime lastSeen;
  final bool isOnline;
  final String preferredLanguage;

  const AppUser({
    required this.uid,
    required this.displayName,
    required this.email,
    this.photoUrl,
    this.rating = 1000,
    this.stats = const GameStats(),
    this.achievements = const [],
    this.friendIds = const [],
    required this.createdAt,
    required this.lastSeen,
    this.isOnline = false,
    this.preferredLanguage = 'uk',
  });

  AppUser copyWith({
    String? uid,
    String? displayName,
    String? email,
    String? photoUrl,
    int? rating,
    GameStats? stats,
    List<Achievement>? achievements,
    List<String>? friendIds,
    DateTime? createdAt,
    DateTime? lastSeen,
    bool? isOnline,
    String? preferredLanguage,
  }) {
    return AppUser(
      uid: uid ?? this.uid,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      rating: rating ?? this.rating,
      stats: stats ?? this.stats,
      achievements: achievements ?? this.achievements,
      friendIds: friendIds ?? this.friendIds,
      createdAt: createdAt ?? this.createdAt,
      lastSeen: lastSeen ?? this.lastSeen,
      isOnline: isOnline ?? this.isOnline,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
    );
  }

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      uid: json['uid'] as String,
      displayName: json['displayName'] as String,
      email: json['email'] as String,
      photoUrl: json['photoUrl'] as String?,
      rating: json['rating'] as int? ?? 1000,
      stats: json['stats'] != null
          ? GameStats.fromJson(json['stats'] as Map<String, dynamic>)
          : const GameStats(),
      achievements: (json['achievements'] as List<dynamic>? ?? [])
          .map((a) => Achievement.fromJson(a as Map<String, dynamic>))
          .toList(),
      friendIds: (json['friendIds'] as List<dynamic>? ?? [])
          .map((e) => e as String)
          .toList(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      lastSeen: DateTime.parse(json['lastSeen'] as String),
      isOnline: json['isOnline'] as bool? ?? false,
      preferredLanguage: json['preferredLanguage'] as String? ?? 'uk',
    );
  }

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'displayName': displayName,
        'email': email,
        'photoUrl': photoUrl,
        'rating': rating,
        'stats': stats.toJson(),
        'achievements': achievements.map((a) => a.toJson()).toList(),
        'friendIds': friendIds,
        'createdAt': createdAt.toIso8601String(),
        'lastSeen': lastSeen.toIso8601String(),
        'isOnline': isOnline,
        'preferredLanguage': preferredLanguage,
      };

  @override
  List<Object?> get props => [uid, displayName, email, rating];
}
