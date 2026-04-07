import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/user.dart';
import '../../providers/auth_provider.dart';
import '../../providers/user_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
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
        title: const Text('Профіль'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Статистика'),
            Tab(text: 'Досягнення'),
            Tab(text: 'Друзі'),
          ],
        ),
      ),
      body: Consumer2<UserProvider, AuthProvider>(
        builder: (context, userProvider, authProvider, _) {
          final appUser = userProvider.user;
          final firebaseUser = authProvider.currentUser;
          if (appUser == null && firebaseUser == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final displayName =
              appUser?.displayName ?? firebaseUser?.displayName ?? 'Player';
          final stats = appUser?.stats ?? const GameStats();
          final achievements = appUser?.achievements ?? const <Achievement>[];
          final rating = appUser?.rating ?? 1000;
          final email = appUser?.email ?? firebaseUser?.email ?? '';
          final photoUrl = appUser?.photoUrl;

          return Column(
            children: [
              _buildProfileHeader(
                displayName: displayName,
                email: email,
                photoUrl: photoUrl,
                rating: rating,
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildStatsTab(stats),
                    _buildAchievementsTab(achievements),
                    _buildFriendsTab(userProvider.friends),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildProfileHeader({
    required String displayName,
    required String email,
    String? photoUrl,
    required int rating,
  }) {

    return Container(
      padding: const EdgeInsets.all(20),
      color: Theme.of(context).colorScheme.primary,
      child: Row(
        children: [
          CircleAvatar(
            radius: 36,
            backgroundImage: photoUrl != null ? NetworkImage(photoUrl) : null,
            child: photoUrl == null
                ? Text(
                    displayName.isNotEmpty
                        ? displayName[0].toUpperCase()
                        : '?',
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  )
                : null,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  email,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.amber,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '⭐ $rating',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.white),
            onPressed: () => _showEditProfileDialog(displayName),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsTab(GameStats stats) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: _statCard('Всього ігор', stats.totalGames.toString(), Icons.sports_esports, Colors.blue)),
              const SizedBox(width: 8),
              Expanded(child: _statCard('Перемог', stats.wins.toString(), Icons.emoji_events, Colors.green)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _statCard('Поразок', stats.losses.toString(), Icons.sentiment_dissatisfied, Colors.red)),
              const SizedBox(width: 8),
              Expanded(child: _statCard('Серія', stats.bestStreak.toString(), Icons.local_fire_department, Colors.orange)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _statCard(
                  'Відсоток перемог',
                  '${(stats.winRate * 100).toStringAsFixed(1)}%',
                  Icons.percent,
                  Colors.purple,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _statCard(
                  'Середній бал',
                  stats.averageScore.toStringAsFixed(1),
                  Icons.bar_chart,
                  Colors.teal,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
            ),
            Text(label, style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _buildAchievementsTab(List<Achievement> achievements) {
    final allTypes = AchievementType.values;
    final unlockedTypes = achievements.map((a) => a.type).toSet();

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: allTypes.length,
      itemBuilder: (context, index) {
        final type = allTypes[index];
        final isUnlocked = unlockedTypes.contains(type);
        final info = _achievementInfo(type);

        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: isUnlocked ? Colors.amber : Colors.grey.shade300,
              child: Icon(
                isUnlocked ? Icons.emoji_events : Icons.lock_outline,
                color: isUnlocked ? Colors.white : Colors.grey,
              ),
            ),
            title: Text(
              info['title']!,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isUnlocked ? null : Colors.grey,
              ),
            ),
            subtitle: Text(info['description']!),
            trailing: isUnlocked
                ? const Icon(Icons.check_circle, color: Colors.green)
                : null,
          ),
        );
      },
    );
  }

  Map<String, String> _achievementInfo(AchievementType type) {
    return switch (type) {
      AchievementType.firstWin => {
          'title': 'Перша перемога',
          'description': 'Виграйте свою першу гру',
        },
      AchievementType.tenWins => {
          'title': '10 перемог',
          'description': 'Виграйте 10 ігор',
        },
      AchievementType.fiftyWins => {
          'title': '50 перемог',
          'description': 'Виграйте 50 ігор',
        },
      AchievementType.hundredWins => {
          'title': '100 перемог',
          'description': 'Виграйте 100 ігор',
        },
      AchievementType.winStreak5 => {
          'title': 'Серія 5',
          'description': 'Виграйте 5 ігор підряд',
        },
      AchievementType.winStreak10 => {
          'title': 'Серія 10',
          'description': 'Виграйте 10 ігор підряд',
        },
      AchievementType.perfectGame => {
          'title': 'Ідеальна гра',
          'description': 'Виграйте без пропусків ходу',
        },
      AchievementType.playedFirstGame => {
          'title': 'Початківець',
          'description': 'Зіграйте свою першу гру',
        },
      AchievementType.playedTenGames => {
          'title': 'Досвідчений',
          'description': 'Зіграйте 10 ігор',
        },
      AchievementType.playedHundredGames => {
          'title': 'Ветеран',
          'description': 'Зіграйте 100 ігор',
        },
    };
  }

  Widget _buildFriendsTab(List<AppUser> friends) {
    if (friends.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.people_outline, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text('Немає друзів'),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () => _showAddFriendDialog(),
              child: const Text('Додати друга'),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: ElevatedButton.icon(
            onPressed: _showAddFriendDialog,
            icon: const Icon(Icons.person_add),
            label: const Text('Додати друга'),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: friends.length,
            itemBuilder: (context, index) {
              final friend = friends[index];
              return ListTile(
                leading: CircleAvatar(
                  child: Text(friend.displayName[0].toUpperCase()),
                ),
                title: Text(friend.displayName),
                subtitle: Text('Рейтинг: ${friend.rating}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (friend.isOnline)
                      const Icon(Icons.circle, color: Colors.green, size: 10),
                    IconButton(
                      icon: const Icon(Icons.person_remove_outlined),
                      onPressed: () => context
                          .read<UserProvider>()
                          .removeFriend(friend.uid),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _showAddFriendDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Додати друга'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'ID користувача або email',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Скасувати'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<UserProvider>().addFriend(controller.text.trim());
            },
            child: const Text('Додати'),
          ),
        ],
      ),
    );
  }

  void _showEditProfileDialog(String currentName) {
    final controller = TextEditingController(text: currentName);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Редагувати профіль'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Ім\'я'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Скасувати'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              context
                  .read<UserProvider>()
                  .updateProfile(displayName: controller.text.trim());
            },
            child: const Text('Зберегти'),
          ),
        ],
      ),
    );
  }
}
