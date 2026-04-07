import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../models/player.dart';
import '../../providers/auth_provider.dart';
import '../../providers/game_provider.dart';
import '../../providers/user_provider.dart';
import '../../router/app_router.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = context.read<AuthProvider>();
      if (authProvider.currentUser != null) {
        context
            .read<UserProvider>()
            .setUser(authProvider.currentUser!);
      }
    });
  }

  void _showNewGameDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => const _NewGameBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;
    final authUser = context.watch<AuthProvider>().currentUser;
    final displayName = user?.displayName ?? authUser?.displayName ?? 'Гравець';

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 180,
            pinned: true,
            actions: [
              IconButton(
                icon: const Icon(Icons.settings_outlined),
                onPressed: () => context.push(AppRoutes.settings),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                'Вітаю, $displayName! 👋',
                style: const TextStyle(fontSize: 16),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Theme.of(context).colorScheme.primary,
                      Theme.of(context).colorScheme.secondary,
                    ],
                  ),
                ),
                child: const Center(
                  child: Text('🁣', style: TextStyle(fontSize: 60)),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Stats card
                if (user != null) _buildStatsCard(user.stats.totalGames, user.stats.wins, user.rating),
                const SizedBox(height: 24),
                // Main menu buttons
                Text(
                  'Нова гра',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),
                _buildMenuGrid(),
                const SizedBox(height: 24),
                // Quick actions
                Text(
                  'Інше',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),
                _buildQuickActions(),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCard(int games, int wins, int rating) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _statItem('Ігор', games.toString(), Icons.sports_esports),
            _divider(),
            _statItem('Перемог', wins.toString(), Icons.emoji_events),
            _divider(),
            _statItem('Рейтинг', rating.toString(), Icons.star),
          ],
        ),
      ),
    );
  }

  Widget _statItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }

  Widget _divider() => Container(
        height: 40,
        width: 1,
        color: Theme.of(context).dividerColor,
      );

  Widget _buildMenuGrid() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.4,
      children: [
        _menuCard(
          icon: Icons.person,
          title: 'Один гравець',
          subtitle: 'Гра з AI',
          color: Colors.green,
          onTap: _showNewGameDialog,
        ),
        _menuCard(
          icon: Icons.group,
          title: 'Мультиплеєр',
          subtitle: 'Гра онлайн',
          color: Colors.blue,
          onTap: () => _showMultiplayerDialog(),
        ),
        _menuCard(
          icon: Icons.leaderboard,
          title: 'Рейтинги',
          subtitle: 'Таблиця лідерів',
          color: Colors.orange,
          onTap: () => context.push(AppRoutes.leaderboard),
        ),
        _menuCard(
          icon: Icons.person_outline,
          title: 'Профіль',
          subtitle: 'Статистика',
          color: Colors.purple,
          onTap: () => context.push(AppRoutes.profile),
        ),
      ],
    );
  }

  Widget _menuCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [color.withOpacity(0.7), color],
            ),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: Colors.white, size: 32),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      children: [
        ListTile(
          leading: const CircleAvatar(child: Icon(Icons.history)),
          title: const Text('Мої ігри'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {},
        ),
        ListTile(
          leading: const CircleAvatar(child: Icon(Icons.emoji_events)),
          title: const Text('Досягнення'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push(AppRoutes.profile),
        ),
        ListTile(
          leading: const CircleAvatar(child: Icon(Icons.people)),
          title: const Text('Друзі'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push(AppRoutes.profile),
        ),
        ListTile(
          leading: const CircleAvatar(child: Icon(Icons.logout)),
          title: const Text('Вийти'),
          onTap: () async {
            await context.read<AuthProvider>().signOut();
            if (mounted) context.go(AppRoutes.login);
          },
        ),
      ],
    );
  }

  void _showMultiplayerDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Мультиплеєр'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.add),
              title: const Text('Створити гру'),
              onTap: () {
                Navigator.pop(context);
                _startOnlineGame();
              },
            ),
            ListTile(
              leading: const Icon(Icons.search),
              title: const Text('Приєднатись за кодом'),
              onTap: () {
                Navigator.pop(context);
                _showJoinGameDialog();
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Скасувати'),
          ),
        ],
      ),
    );
  }

  Future<void> _startOnlineGame() async {
    final authProvider = context.read<AuthProvider>();
    final gameProvider = context.read<GameProvider>();
    final user = authProvider.currentUser;
    if (user == null) return;

    await gameProvider.startOnlineGame(
      playerId: user.uid,
      playerName: user.displayName,
      playerAvatar: user.photoUrl,
    );

    if (mounted) {
      final inviteCode = gameProvider.game?.inviteCode;
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Гру створено!'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Поділіться кодом запрошення:'),
              const SizedBox(height: 8),
              Text(
                inviteCode ?? '',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 4,
                    ),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                context.push(AppRoutes.game);
              },
              child: const Text('Перейти до гри'),
            ),
          ],
        ),
      );
    }
  }

  void _showJoinGameDialog() {
    final codeController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Приєднатись до гри'),
        content: TextField(
          controller: codeController,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(
            labelText: 'Код запрошення',
            hintText: 'XXXXXX',
          ),
          maxLength: 6,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Скасувати'),
          ),
          ElevatedButton(
            onPressed: () async {
              final code = codeController.text.trim().toUpperCase();
              if (code.length != 6) return;
              Navigator.pop(context);
              await _joinGameByCode(code);
            },
            child: const Text('Приєднатись'),
          ),
        ],
      ),
    );
  }

  Future<void> _joinGameByCode(String code) async {
    final authProvider = context.read<AuthProvider>();
    final gameProvider = context.read<GameProvider>();
    final user = authProvider.currentUser;
    if (user == null) return;

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Пошук гри...')),
    );

    await gameProvider.joinOnlineGame(
      gameId: code,
      playerId: user.uid,
      playerName: user.displayName,
      playerAvatar: user.photoUrl,
    );

    if (mounted && gameProvider.state == GameProviderState.inGame) {
      context.push(AppRoutes.game);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Гру не знайдено. Перевірте код.')),
      );
    }
  }
}

// ─── New Game Bottom Sheet ────────────────────────────────────────────────────

class _NewGameBottomSheet extends StatefulWidget {
  const _NewGameBottomSheet();

  @override
  State<_NewGameBottomSheet> createState() => _NewGameBottomSheetState();
}

class _NewGameBottomSheetState extends State<_NewGameBottomSheet> {
  AiDifficulty _difficulty = AiDifficulty.medium;
  int _aiCount = 1;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Нова гра з AI',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 24),
          const Text('Складність AI:'),
          const SizedBox(height: 8),
          SegmentedButton<AiDifficulty>(
            segments: const [
              ButtonSegment(value: AiDifficulty.easy, label: Text('Легко')),
              ButtonSegment(value: AiDifficulty.medium, label: Text('Середньо')),
              ButtonSegment(value: AiDifficulty.hard, label: Text('Важко')),
            ],
            selected: {_difficulty},
            onSelectionChanged: (val) =>
                setState(() => _difficulty = val.first),
          ),
          const SizedBox(height: 16),
          const Text('Кількість AI опонентів:'),
          Row(
            children: [
              IconButton(
                onPressed: _aiCount > 1
                    ? () => setState(() => _aiCount--)
                    : null,
                icon: const Icon(Icons.remove_circle_outline),
              ),
              Text(
                '$_aiCount',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              IconButton(
                onPressed: _aiCount < 3
                    ? () => setState(() => _aiCount++)
                    : null,
                icon: const Icon(Icons.add_circle_outline),
              ),
            ],
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _startGame,
            child: const Text('Почати гру'),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Future<void> _startGame() async {
    Navigator.pop(context);
    final authProvider = context.read<AuthProvider>();
    final gameProvider = context.read<GameProvider>();
    final user = authProvider.currentUser;

    await gameProvider.startSinglePlayerGame(
      playerId: user?.uid ?? 'guest',
      playerName: user?.displayName ?? 'Гравець',
      playerAvatar: user?.photoUrl,
      difficulty: _difficulty,
      aiCount: _aiCount,
    );

    if (context.mounted) {
      context.push(AppRoutes.game);
    }
  }
}
