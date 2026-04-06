import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/domino.dart';
import 'domino_tile_widget.dart';

/// Displays the current player's hand of domino tiles.
class PlayerHandWidget extends StatefulWidget {
  final List<DominoTile> tiles;
  final bool isMyTurn;
  final List<({DominoTile tile, bool atStart})> validMoves;
  final void Function(DominoTile tile)? onTileTap;

  const PlayerHandWidget({
    super.key,
    required this.tiles,
    this.isMyTurn = false,
    this.validMoves = const [],
    this.onTileTap,
  });

  @override
  State<PlayerHandWidget> createState() => _PlayerHandWidgetState();
}

class _PlayerHandWidgetState extends State<PlayerHandWidget> {
  DominoTile? _selectedTile;

  Set<DominoTile> get _playableTiles =>
      widget.validMoves.map((m) => m.tile).toSet();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 140,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        border: Border(
          top: BorderSide(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(
              widget.isMyTurn
                  ? AppLocalizations.of(context).yourTurn
                  : AppLocalizations.of(context).yourTiles,
              style: TextStyle(
                fontSize: 12,
                color: widget.isMyTurn
                    ? Colors.green
                    : Theme.of(context).colorScheme.onSurfaceVariant,
                fontWeight:
                    widget.isMyTurn ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              itemCount: widget.tiles.length,
              itemBuilder: (context, index) {
                final tile = widget.tiles[index];
                final isPlayable =
                    widget.isMyTurn && _playableTiles.contains(tile);
                final isSelected = _selectedTile == tile;

                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: DominoTileWidget(
                    tile: tile,
                    isSelected: isSelected,
                    isPlayable: isPlayable,
                    size: 36,
                    onTap: widget.isMyTurn
                        ? () {
                            if (!isPlayable) return;
                            setState(() {
                              _selectedTile = isSelected ? null : tile;
                            });
                            if (!isSelected) {
                              widget.onTileTap?.call(tile);
                              setState(() => _selectedTile = null);
                            }
                          }
                        : null,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
