import 'package:equatable/equatable.dart';

import 'domino.dart';
import 'player.dart';

enum GameStatus {
  waiting,
  inProgress,
  finished,
  abandoned,
}

enum GameMode {
  singlePlayer,
  localMultiplayer,
  onlineMultiplayer,
}

/// Represents the current state of the domino game board.
class GameBoard extends Equatable {
  final List<DominoTile> chain;
  final int leftEnd;
  final int rightEnd;

  const GameBoard({
    this.chain = const [],
    this.leftEnd = -1,
    this.rightEnd = -1,
  });

  bool get isEmpty => chain.isEmpty;

  /// Checks if [tile] can be placed on the board.
  bool canPlace(DominoTile tile) {
    if (isEmpty) return true;
    return tile.matches(leftEnd) || tile.matches(rightEnd);
  }

  /// Returns a new board with the [tile] placed at the start or end.
  GameBoard placeTile(DominoTile tile, {required bool atStart}) {
    if (isEmpty) {
      return GameBoard(
        chain: [tile],
        leftEnd: tile.left,
        rightEnd: tile.right,
      );
    }

    final newChain = List<DominoTile>.from(chain);
    if (atStart) {
      final oriented = tile.orientedWith(leftEnd, atStart: true);
      newChain.insert(0, oriented);
      return GameBoard(
        chain: newChain,
        leftEnd: oriented.left,
        rightEnd: rightEnd,
      );
    } else {
      final oriented = tile.orientedWith(rightEnd, atStart: false);
      newChain.add(oriented);
      return GameBoard(
        chain: newChain,
        leftEnd: leftEnd,
        rightEnd: oriented.right,
      );
    }
  }

  factory GameBoard.fromJson(Map<String, dynamic> json) {
    return GameBoard(
      chain: (json['chain'] as List<dynamic>? ?? [])
          .map((t) => DominoTile.fromJson(t as Map<String, dynamic>))
          .toList(),
      leftEnd: json['leftEnd'] as int? ?? -1,
      rightEnd: json['rightEnd'] as int? ?? -1,
    );
  }

  Map<String, dynamic> toJson() => {
        'chain': chain.map((t) => t.toJson()).toList(),
        'leftEnd': leftEnd,
        'rightEnd': rightEnd,
      };

  @override
  List<Object?> get props => [chain, leftEnd, rightEnd];
}

/// Represents a complete domino game.
class Game extends Equatable {
  final String id;
  final GameMode mode;
  final GameStatus status;
  final List<Player> players;
  final GameBoard board;
  final List<DominoTile> boneyard;
  final int currentPlayerIndex;
  final String? winnerId;
  final DateTime createdAt;
  final DateTime? finishedAt;
  final Map<String, int> scores;
  final int roundNumber;
  final List<String> moveHistory;
  final String? inviteCode;

  const Game({
    required this.id,
    required this.mode,
    this.status = GameStatus.waiting,
    required this.players,
    this.board = const GameBoard(),
    this.boneyard = const [],
    this.currentPlayerIndex = 0,
    this.winnerId,
    required this.createdAt,
    this.finishedAt,
    this.scores = const {},
    this.roundNumber = 1,
    this.moveHistory = const [],
    this.inviteCode,
  });

  Player get currentPlayer => players[currentPlayerIndex];

  bool get isFinished => status == GameStatus.finished;

  bool get isInProgress => status == GameStatus.inProgress;

  int get nextPlayerIndex => (currentPlayerIndex + 1) % players.length;

  Game copyWith({
    String? id,
    GameMode? mode,
    GameStatus? status,
    List<Player>? players,
    GameBoard? board,
    List<DominoTile>? boneyard,
    int? currentPlayerIndex,
    String? winnerId,
    DateTime? createdAt,
    DateTime? finishedAt,
    Map<String, int>? scores,
    int? roundNumber,
    List<String>? moveHistory,
    String? inviteCode,
  }) {
    return Game(
      id: id ?? this.id,
      mode: mode ?? this.mode,
      status: status ?? this.status,
      players: players ?? this.players,
      board: board ?? this.board,
      boneyard: boneyard ?? this.boneyard,
      currentPlayerIndex: currentPlayerIndex ?? this.currentPlayerIndex,
      winnerId: winnerId ?? this.winnerId,
      createdAt: createdAt ?? this.createdAt,
      finishedAt: finishedAt ?? this.finishedAt,
      scores: scores ?? this.scores,
      roundNumber: roundNumber ?? this.roundNumber,
      moveHistory: moveHistory ?? this.moveHistory,
      inviteCode: inviteCode ?? this.inviteCode,
    );
  }

  factory Game.fromJson(Map<String, dynamic> json) {
    return Game(
      id: json['id'] as String,
      mode: GameMode.values.firstWhere(
        (e) => e.name == json['mode'],
        orElse: () => GameMode.singlePlayer,
      ),
      status: GameStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => GameStatus.waiting,
      ),
      players: (json['players'] as List<dynamic>? ?? [])
          .map((p) => Player.fromJson(p as Map<String, dynamic>))
          .toList(),
      board: json['board'] != null
          ? GameBoard.fromJson(json['board'] as Map<String, dynamic>)
          : const GameBoard(),
      boneyard: (json['boneyard'] as List<dynamic>? ?? [])
          .map((t) => DominoTile.fromJson(t as Map<String, dynamic>))
          .toList(),
      currentPlayerIndex: json['currentPlayerIndex'] as int? ?? 0,
      winnerId: json['winnerId'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      finishedAt: json['finishedAt'] != null
          ? DateTime.parse(json['finishedAt'] as String)
          : null,
      scores: (json['scores'] as Map<String, dynamic>? ?? {})
          .map((k, v) => MapEntry(k, v as int)),
      roundNumber: json['roundNumber'] as int? ?? 1,
      moveHistory: (json['moveHistory'] as List<dynamic>? ?? [])
          .map((e) => e as String)
          .toList(),
      inviteCode: json['inviteCode'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'mode': mode.name,
        'status': status.name,
        'players': players.map((p) => p.toJson()).toList(),
        'board': board.toJson(),
        'boneyard': boneyard.map((t) => t.toJson()).toList(),
        'currentPlayerIndex': currentPlayerIndex,
        'winnerId': winnerId,
        'createdAt': createdAt.toIso8601String(),
        'finishedAt': finishedAt?.toIso8601String(),
        'scores': scores,
        'roundNumber': roundNumber,
        'moveHistory': moveHistory,
        'inviteCode': inviteCode,
      };

  @override
  List<Object?> get props => [id, status, players, board, currentPlayerIndex];
}
