import 'package:equatable/equatable.dart';

import 'domino.dart';

enum PlayerType { human, ai }

enum AiDifficulty { easy, medium, hard }

/// Represents a player in the domino game.
class Player extends Equatable {
  final String id;
  final String name;
  final String? avatarUrl;
  final PlayerType type;
  final AiDifficulty? aiDifficulty;
  final List<DominoTile> hand;
  final int score;
  final bool isCurrentTurn;
  final bool hasPassed;

  const Player({
    required this.id,
    required this.name,
    this.avatarUrl,
    required this.type,
    this.aiDifficulty,
    this.hand = const [],
    this.score = 0,
    this.isCurrentTurn = false,
    this.hasPassed = false,
  });

  bool get isHuman => type == PlayerType.human;
  bool get isAI => type == PlayerType.ai;
  int get handPipCount => hand.fold(0, (sum, tile) => sum + tile.totalPips);

  Player copyWith({
    String? id,
    String? name,
    String? avatarUrl,
    PlayerType? type,
    AiDifficulty? aiDifficulty,
    List<DominoTile>? hand,
    int? score,
    bool? isCurrentTurn,
    bool? hasPassed,
  }) {
    return Player(
      id: id ?? this.id,
      name: name ?? this.name,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      type: type ?? this.type,
      aiDifficulty: aiDifficulty ?? this.aiDifficulty,
      hand: hand ?? this.hand,
      score: score ?? this.score,
      isCurrentTurn: isCurrentTurn ?? this.isCurrentTurn,
      hasPassed: hasPassed ?? this.hasPassed,
    );
  }

  factory Player.createHuman({
    required String id,
    required String name,
    String? avatarUrl,
  }) {
    return Player(
      id: id,
      name: name,
      avatarUrl: avatarUrl,
      type: PlayerType.human,
    );
  }

  factory Player.createAI({
    String? id,
    String name = 'AI',
    AiDifficulty difficulty = AiDifficulty.medium,
  }) {
    return Player(
      id: id ?? 'ai_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      type: PlayerType.ai,
      aiDifficulty: difficulty,
    );
  }

  factory Player.fromJson(Map<String, dynamic> json) {
    return Player(
      id: json['id'] as String,
      name: json['name'] as String,
      avatarUrl: json['avatarUrl'] as String?,
      type: PlayerType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => PlayerType.human,
      ),
      aiDifficulty: json['aiDifficulty'] != null
          ? AiDifficulty.values.firstWhere(
              (e) => e.name == json['aiDifficulty'],
              orElse: () => AiDifficulty.medium,
            )
          : null,
      hand: (json['hand'] as List<dynamic>? ?? [])
          .map((t) => DominoTile.fromJson(t as Map<String, dynamic>))
          .toList(),
      score: json['score'] as int? ?? 0,
      isCurrentTurn: json['isCurrentTurn'] as bool? ?? false,
      hasPassed: json['hasPassed'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'avatarUrl': avatarUrl,
        'type': type.name,
        'aiDifficulty': aiDifficulty?.name,
        'hand': hand.map((t) => t.toJson()).toList(),
        'score': score,
        'isCurrentTurn': isCurrentTurn,
        'hasPassed': hasPassed,
      };

  @override
  List<Object?> get props => [id, name, type, hand, score, isCurrentTurn];
}
