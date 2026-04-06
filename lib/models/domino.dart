import 'package:equatable/equatable.dart';

/// Represents a single domino tile with two sides (left and right pips).
class DominoTile extends Equatable {
  final int left;
  final int right;
  final bool isFlipped;

  const DominoTile({
    required this.left,
    required this.right,
    this.isFlipped = false,
  });

  /// Creates a copy of the tile with optional new values.
  DominoTile copyWith({
    int? left,
    int? right,
    bool? isFlipped,
  }) {
    return DominoTile(
      left: left ?? this.left,
      right: right ?? this.right,
      isFlipped: isFlipped ?? this.isFlipped,
    );
  }

  /// Returns the tile flipped (left and right swapped).
  DominoTile get flipped => DominoTile(
        left: right,
        right: left,
        isFlipped: !isFlipped,
      );

  /// Total pip count on this tile.
  int get totalPips => left + right;

  /// Returns true if this is a double tile (both sides equal).
  bool get isDouble => left == right;

  /// Returns true if either side matches the given value.
  bool matches(int value) => left == value || right == value;

  /// Returns the matching side value (the side not equal to [value]).
  /// Returns -1 if neither side matches.
  int getOtherSide(int value) {
    if (left == value) return right;
    if (right == value) return left;
    return -1;
  }

  /// Returns the tile oriented so the matching side [value] is on the left.
  DominoTile orientedWith(int value, {required bool atStart}) {
    if (atStart) {
      // At start: matching side should be on the right (connecting to chain)
      if (right == value) return this;
      if (left == value) return flipped;
    } else {
      // At end: matching side should be on the left (connecting to chain)
      if (left == value) return this;
      if (right == value) return flipped;
    }
    return this;
  }

  factory DominoTile.fromJson(Map<String, dynamic> json) {
    return DominoTile(
      left: json['left'] as int,
      right: json['right'] as int,
      isFlipped: json['isFlipped'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'left': left,
        'right': right,
        'isFlipped': isFlipped,
      };

  @override
  String toString() => '[$left|$right]';

  @override
  List<Object?> get props => [left, right, isFlipped];
}

/// Generates the standard set of 28 domino tiles.
List<DominoTile> generateStandardSet() {
  final tiles = <DominoTile>[];
  for (int i = 0; i <= 6; i++) {
    for (int j = i; j <= 6; j++) {
      tiles.add(DominoTile(left: i, right: j));
    }
  }
  return tiles;
}
