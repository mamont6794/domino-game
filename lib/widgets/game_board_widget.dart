import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/game.dart';
import 'domino_tile_widget.dart';

/// Displays the game board with the chain of played domino tiles.
class GameBoardWidget extends StatelessWidget {
  final GameBoard board;

  const GameBoardWidget({super.key, required this.board});

  @override
  Widget build(BuildContext context) {
    if (board.isEmpty) {
      return Container(
        decoration: _boardDecoration(context),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.add_circle_outline,
                size: 48,
                color: Colors.white.withOpacity(0.5),
              ),
              const SizedBox(height: 8),
              Builder(
                builder: (ctx) => Text(
                  AppLocalizations.of(ctx).newGame,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      decoration: _boardDecoration(context),
      child: Column(
        children: [
          // End indicators
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _endIndicator(board.leftEnd, isLeft: true),
                Text(
                  '${board.chain.length} кісток',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                  ),
                ),
                _endIndicator(board.rightEnd, isLeft: false),
              ],
            ),
          ),
          // Chain scroll
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: board.chain.asMap().entries.map((entry) {
                  final tile = entry.value;
                  return Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: DominoTileWidget(
                      tile: tile,
                      isHorizontal: true,
                      size: 30,
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration _boardDecoration(BuildContext context) {
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFF1B5E20),
          const Color(0xFF2E7D32),
        ],
      ),
    );
  }

  Widget _endIndicator(int value, {required bool isLeft}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black38,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          if (!isLeft) const SizedBox(width: 4),
          if (!isLeft)
            Text(
              '$value',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          Icon(
            isLeft ? Icons.arrow_back : Icons.arrow_forward,
            color: Colors.white70,
            size: 14,
          ),
          if (isLeft)
            Text(
              '$value',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
        ],
      ),
    );
  }
}
