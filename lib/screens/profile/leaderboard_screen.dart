import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/user.dart';
import '../../providers/user_provider.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UserProvider>().loadLeaderboard();
      context.read<UserProvider>().loadFriends();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Рейтинги'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Глобальний'),
            Tab(text: 'Друзі'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildLeaderboard(false),
          _buildLeaderboard(true),
        ],
      ),
    );
  }

  Widget _buildLeaderboard(bool friendsOnly) {
    return Consumer<UserProvider>(
      builder: (context, userProvider, _) {
        if (userProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final players =
            friendsOnly ? userProvider.friends : userProvider.leaderboard;

        if (players.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.leaderboard, size: 64, color: Colors.grey),
                const SizedBox(height: 16),
                Text(
                  friendsOnly
                      ? 'Немає друзів у рейтингу'
                      : 'Рейтинг порожній',
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: players.length,
          itemBuilder: (context, index) {
            final player = players[index];
            return _buildPlayerTile(player, index + 1);
          },
        );
      },
    );
  }

  Widget _buildPlayerTile(AppUser player, int rank) {
    final isTop3 = rank <= 3;
    final medalColors = {1: Colors.amber, 2: Colors.grey, 3: Colors.brown};

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: ListTile(
        leading: SizedBox(
          width: 48,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isTop3)
                Icon(Icons.emoji_events, color: medalColors[rank], size: 28)
              else
                Text(
                  '#$rank',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
            ],
          ),
        ),
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundImage: player.photoUrl != null
                  ? NetworkImage(player.photoUrl!)
                  : null,
              child: player.photoUrl == null
                  ? Text(
                      player.displayName.isNotEmpty
                          ? player.displayName[0].toUpperCase()
                          : '?',
                    )
                  : null,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    player.displayName,
                    style: TextStyle(
                      fontWeight: isTop3 ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  Text(
                    '${player.stats.wins}W / ${player.stats.totalGames}G',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${player.rating}',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const Text('pts', style: TextStyle(fontSize: 10)),
          ],
        ),
      ),
    );
  }
}
