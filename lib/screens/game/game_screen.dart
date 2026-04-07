import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../models/domino.dart';
import '../../models/game.dart';
import '../../providers/auth_provider.dart';
import '../../providers/game_provider.dart';
import '../../router/app_router.dart';
import '../../widgets/game_board_widget.dart';
import '../../widgets/player_hand_widget.dart';

class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final shouldExit = await _showExitDialog(context);
        if (shouldExit && context.mounted) {
          context.read<GameProvider>().resetGame();
          context.go(AppRoutes.home);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Доміно'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () async {
              final shouldExit = await _showExitDialog(context);
              if (shouldExit && context.mounted) {
                context.read<GameProvider>().resetGame();
                context.go(AppRoutes.home);
              }
            },
          ),
          actions: [
            Consumer<GameProvider>(
              builder: (context, gameProvider, _) {
                final game = gameProvider.game;
                if (game == null) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Center(
                    child: Text(
                      'Бонеярд: ${game.boneyard.length}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        body: Consumer2<GameProvider, AuthProvider>(
          builder: (context, gameProvider, authProvider, _) {
            if (gameProvider.state == GameProviderState.loading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (gameProvider.state == GameProviderState.waitingForOpponent) {
              return _buildWaitingForOpponent(context, gameProvider);
            }

            if (gameProvider.state == GameProviderState.finished) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (context.mounted) {
                  context.go(AppRoutes.results);
                }
              });
              return const Center(child: CircularProgressIndicator());
            }

            final game = gameProvider.game;
            if (game == null) {
              return const Center(child: Text('Гру не знайдено'));
            }

            final currentUserId = authProvider.currentUser?.uid ?? 'guest';
            final humanPlayer = game.players.firstWhere(
              (p) => p.id == currentUserId,
              orElse: () => game.players.first,
            );
            final isMyTurn = game.currentPlayer.id == humanPlayer.id;

            return Column(
              children: [
                // Opponents area
                _buildOpponentsArea(game, currentUserId),
                // Game board
                Expanded(
                  child: GameBoardWidget(board: game.board),
                ),
                // Action buttons
                if (isMyTurn && humanPlayer.isHuman)
                  _buildActionButtons(context, gameProvider, game),
                // Player hand
                PlayerHandWidget(
                  tiles: humanPlayer.hand,
                  isMyTurn: isMyTurn && humanPlayer.isHuman,
                  validMoves: gameProvider.getValidMoves(),
                  onTileTap: (tile) =>
                      _onTileTap(context, gameProvider, game, tile),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildWaitingForOpponent(
      BuildContext context, GameProvider gameProvider) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 24),
          const Text('Очікування опонента...'),
          const SizedBox(height: 8),
          if (gameProvider.game?.inviteCode != null)
            Column(
              children: [
                const Text('Код запрошення:'),
                Text(
                  gameProvider.game!.inviteCode!,
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        letterSpacing: 4,
                      ),
                ),
              ],
            ),
          const SizedBox(height: 24),
          TextButton(
            onPressed: () {
              gameProvider.resetGame();
              context.go(AppRoutes.home);
            },
            child: const Text('Скасувати'),
          ),
        ],
      ),
    );
  }

  Widget _buildOpponentsArea(Game game, String currentUserId) {
    final opponents =
        game.players.where((p) => p.id != currentUserId).toList();
    return Container(
      padding: const EdgeInsets.all(8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: opponents.map((opponent) {
          final isCurrentTurn = game.currentPlayer.id == opponent.id;
          return Column(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor:
                    isCurrentTurn ? Colors.amber : Colors.grey.shade300,
                child: Text(
                  opponent.name.isNotEmpty
                      ? opponent.name[0].toUpperCase()
                      : 'A',
                  style: TextStyle(
                    color: isCurrentTurn ? Colors.black : Colors.black87,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                opponent.name,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight:
                      isCurrentTurn ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              Text(
                '${opponent.hand.length} 🁣',
                style: const TextStyle(fontSize: 10),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildActionButtons(
    BuildContext context,
    GameProvider gameProvider,
    Game game,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          if (gameProvider.canDraw())
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => gameProvider.drawFromBoneyard(),
                icon: const Icon(Icons.add),
                label: Text('Взяти (${game.boneyard.length})'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                ),
              ),
            ),
          if (gameProvider.canDraw()) const SizedBox(width: 8),
          if (gameProvider.mustPass())
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => gameProvider.passTurn(),
                icon: const Icon(Icons.skip_next),
                label: const Text('Пас'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _onTileTap(
    BuildContext context,
    GameProvider gameProvider,
    Game game,
    DominoTile tile,
  ) {
    final validMoves = gameProvider
        .getValidMoves()
        .where((m) => m.tile == tile)
        .toList();

    if (validMoves.isEmpty) return;

    if (validMoves.length == 1) {
      gameProvider.placeTile(tile, atStart: validMoves.first.atStart);
      return;
    }

    // Show placement choice dialog
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Куди покласти кістку?',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.arrow_back),
            title: Text('На початок (${game.board.leftEnd})'),
            onTap: () {
              Navigator.pop(ctx);
              gameProvider.placeTile(tile, atStart: true);
            },
          ),
          ListTile(
            leading: const Icon(Icons.arrow_forward),
            title: Text('На кінець (${game.board.rightEnd})'),
            onTap: () {
              Navigator.pop(ctx);
              gameProvider.placeTile(tile, atStart: false);
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Future<bool> _showExitDialog(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Вийти з гри?'),
            content: const Text('Гра буде перервана і не зарахована.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Залишитись'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red),
                child: const Text('Вийти'),
              ),
            ],
          ),
        ) ??
        false;
  }
}
