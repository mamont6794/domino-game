import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../providers/auth_provider.dart';
import '../../providers/game_provider.dart';
import '../../providers/user_provider.dart';
import '../../router/app_router.dart';

class ResultsScreen extends StatefulWidget {
  const ResultsScreen({super.key});

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  @override
  void initState() {
    super.initState();
    _updateStats();
  }

  Future<void> _updateStats() async {
    final gameProvider = context.read<GameProvider>();
    final authProvider = context.read<AuthProvider>();
    final userProvider = context.read<UserProvider>();
    final game = gameProvider.game;
    final user = authProvider.currentUser;

    if (game == null || user == null) return;

    final myScore = game.scores[user.uid] ?? 0;
    final won = game.winnerId == user.uid;

    await userProvider.updateStatsAfterGame(won: won, score: myScore);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<GameProvider, AuthProvider>(
      builder: (context, gameProvider, authProvider, _) {
        final game = gameProvider.game;
        final user = authProvider.currentUser;

        if (game == null) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Дані про гру не знайдено'),
                  ElevatedButton(
                    onPressed: () => context.go(AppRoutes.home),
                    child: const Text('Головне меню'),
                  ),
                ],
              ),
            ),
          );
        }

        final winner = game.players.firstWhere(
          (p) => p.id == game.winnerId,
          orElse: () => game.players.first,
        );
        final isMyWin = game.winnerId == user?.uid;

        return Scaffold(
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 20),
                  // Winner header
                  Center(
                    child: Column(
                      children: [
                        Text(
                          isMyWin ? '🏆' : '😢',
                          style: const TextStyle(fontSize: 72),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          isMyWin ? 'Перемога!' : 'Поразка',
                          style: Theme.of(context)
                              .textTheme
                              .headlineLarge
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: isMyWin ? Colors.amber : Colors.grey,
                              ),
                        ),
                        Text(
                          'Переможець: ${winner.name}',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  // Scores
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Результати',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 12),
                          ...game.players.map((player) {
                            final score = game.scores[player.id] ?? 0;
                            final isWinner = player.id == game.winnerId;
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                children: [
                                  if (isWinner)
                                    const Icon(Icons.emoji_events,
                                        color: Colors.amber, size: 20)
                                  else
                                    const SizedBox(width: 20),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      player.name,
                                      style: TextStyle(
                                        fontWeight: isWinner
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '$score очків',
                                    style: TextStyle(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .primary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ),
                  // Game stats
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Статистика гри',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          _statRow('Ходів:', game.moveHistory.length.toString()),
                          _statRow(
                            'Тривалість:',
                            _formatDuration(game.createdAt, game.finishedAt),
                          ),
                          _statRow('Раунд:', game.roundNumber.toString()),
                        ],
                      ),
                    ),
                  ),
                  const Spacer(),
                  // Action buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _shareResult,
                          icon: const Icon(Icons.share),
                          label: const Text('Поділитись'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            gameProvider.resetGame();
                            context.go(AppRoutes.home);
                          },
                          icon: const Icon(Icons.home),
                          label: const Text('Меню'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    onPressed: () {
                      gameProvider.resetGame();
                      // Show new game dialog from home
                      context.go(AppRoutes.home);
                    },
                    icon: const Icon(Icons.replay),
                    label: const Text('Нова гра'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _statRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  String _formatDuration(DateTime start, DateTime? end) {
    if (end == null) return '-';
    final duration = end.difference(start);
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes}хв ${seconds}с';
  }

  Future<void> _shareResult() async {
    final game = context.read<GameProvider>().game;
    if (game == null) return;

    final winner = game.players.firstWhere(
      (p) => p.id == game.winnerId,
      orElse: () => game.players.first,
    );

    final scores = game.players.map((p) {
      return '${p.name}: ${game.scores[p.id] ?? 0} очків';
    }).join('\n');

    await Share.share(
      'Я зіграв у Доміно! 🎯\n\nПереможець: ${winner.name}\n\n$scores\n\n#DominoGame',
    );
  }
}
