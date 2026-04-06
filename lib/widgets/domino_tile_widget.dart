import 'package:flutter/material.dart';

import '../models/domino.dart';

/// Visual representation of a single domino tile.
class DominoTileWidget extends StatelessWidget {
  final DominoTile tile;
  final bool isSelected;
  final bool isPlayable;
  final bool isHorizontal;
  final double size;
  final VoidCallback? onTap;

  const DominoTileWidget({
    super.key,
    required this.tile,
    this.isSelected = false,
    this.isPlayable = false,
    this.isHorizontal = false,
    this.size = 48,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tileColor = isSelected
        ? Colors.amber.shade300
        : isPlayable
            ? Colors.green.shade100
            : Colors.white;

    final borderColor = isSelected
        ? Colors.amber
        : isPlayable
            ? Colors.green
            : Colors.black87;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        transform: isSelected
            ? (Matrix4.identity()..translate(0.0, -6.0))
            : Matrix4.identity(),
        child: Container(
          decoration: BoxDecoration(
            color: tileColor,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: borderColor, width: isSelected ? 2 : 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 4,
                offset: const Offset(1, 2),
              ),
            ],
          ),
          child: isHorizontal
              ? _buildHorizontalTile()
              : _buildVerticalTile(),
        ),
      ),
    );
  }

  Widget _buildVerticalTile() {
    final pipsSize = size * 0.38;
    final tileWidth = size;
    final tileHeight = size * 2.1;

    return SizedBox(
      width: tileWidth,
      height: tileHeight,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _PipGrid(pips: tile.left, size: pipsSize),
          Container(height: 1, color: Colors.black54),
          _PipGrid(pips: tile.right, size: pipsSize),
        ],
      ),
    );
  }

  Widget _buildHorizontalTile() {
    final pipsSize = size * 0.38;
    final tileHeight = size;
    final tileWidth = size * 2.1;

    return SizedBox(
      width: tileWidth,
      height: tileHeight,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _PipGrid(pips: tile.left, size: pipsSize),
          Container(width: 1, color: Colors.black54),
          _PipGrid(pips: tile.right, size: pipsSize),
        ],
      ),
    );
  }
}

/// Renders pips (dots) in a domino pattern.
class _PipGrid extends StatelessWidget {
  final int pips;
  final double size;

  const _PipGrid({required this.pips, required this.size});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: _buildPips(),
    );
  }

  Widget _buildPips() {
    final pipSize = size * 0.22;

    // Pip positions for 0-6 using a 3x3 grid
    const positions = {
      0: <List<int>>[],
      1: [
        [1, 1]
      ],
      2: [
        [0, 0],
        [2, 2]
      ],
      3: [
        [0, 0],
        [1, 1],
        [2, 2]
      ],
      4: [
        [0, 0],
        [0, 2],
        [2, 0],
        [2, 2]
      ],
      5: [
        [0, 0],
        [0, 2],
        [1, 1],
        [2, 0],
        [2, 2]
      ],
      6: [
        [0, 0],
        [0, 2],
        [1, 0],
        [1, 2],
        [2, 0],
        [2, 2]
      ],
    };

    final pipPositions = positions[pips] ?? [];

    return Stack(
      children: pipPositions.map((pos) {
        final row = pos[0];
        final col = pos[1];
        final left = (col / 2) * (size - pipSize);
        final top = (row / 2) * (size - pipSize);

        return Positioned(
          left: left,
          top: top,
          child: Container(
            width: pipSize,
            height: pipSize,
            decoration: const BoxDecoration(
              color: Colors.black87,
              shape: BoxShape.circle,
            ),
          ),
        );
      }).toList(),
    );
  }
}
