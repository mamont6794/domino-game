import 'package:flutter/material.dart';

import '../models/user.dart';
import '../services/firebase_service.dart';

/// Provider managing the current user's profile and stats.
class UserProvider extends ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();

  AppUser? _user;
  List<AppUser> _leaderboard = [];
  List<AppUser> _friends = [];
  bool _isLoading = false;

  AppUser? get user => _user;
  List<AppUser> get leaderboard => _leaderboard;
  List<AppUser> get friends => _friends;
  bool get isLoading => _isLoading;

  void setUser(AppUser user) {
    _user = user;
    notifyListeners();
  }

  Future<void> loadUser(String uid) async {
    _isLoading = true;
    notifyListeners();

    _user = await _firebaseService.getUserProfile(uid);

    _isLoading = false;
    notifyListeners();
  }

  Future<void> updateProfile({
    String? displayName,
    String? photoUrl,
    String? preferredLanguage,
  }) async {
    if (_user == null) return;

    final updated = _user!.copyWith(
      displayName: displayName,
      photoUrl: photoUrl,
      preferredLanguage: preferredLanguage,
    );

    await _firebaseService.updateUserProfile(updated);
    _user = updated;
    notifyListeners();
  }

  Future<void> loadLeaderboard() async {
    _isLoading = true;
    notifyListeners();

    _leaderboard = await _firebaseService.getTopPlayers(limit: 50);

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadFriends() async {
    if (_user == null) return;

    _isLoading = true;
    notifyListeners();

    _friends = await _firebaseService.getFriends(_user!.friendIds);

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addFriend(String friendId) async {
    if (_user == null) return;
    await _firebaseService.addFriend(_user!.uid, friendId);
    _user = _user!.copyWith(
      friendIds: [..._user!.friendIds, friendId],
    );
    notifyListeners();
    await loadFriends();
  }

  Future<void> removeFriend(String friendId) async {
    if (_user == null) return;
    await _firebaseService.removeFriend(_user!.uid, friendId);
    final updatedFriends = List<String>.from(_user!.friendIds)
      ..remove(friendId);
    _user = _user!.copyWith(friendIds: updatedFriends);
    _friends.removeWhere((f) => f.uid == friendId);
    notifyListeners();
  }

  Future<void> updateStatsAfterGame({
    required bool won,
    required int score,
  }) async {
    if (_user == null) return;

    final stats = _user!.stats;
    final newStreak = won ? stats.currentStreak + 1 : 0;
    final updatedStats = stats.copyWith(
      totalGames: stats.totalGames + 1,
      wins: won ? stats.wins + 1 : stats.wins,
      losses: won ? stats.losses : stats.losses + 1,
      totalScore: stats.totalScore + score,
      highScore: score > stats.highScore ? score : stats.highScore,
      currentStreak: newStreak,
      bestStreak: newStreak > stats.bestStreak ? newStreak : stats.bestStreak,
    );

    await _firebaseService.updateStats(_user!.uid, updatedStats);
    _user = _user!.copyWith(stats: updatedStats);
    notifyListeners();

    await _checkAndUnlockAchievements(updatedStats);
  }

  Future<void> _checkAndUnlockAchievements(GameStats stats) async {
    if (_user == null) return;

    final existing = _user!.achievements.map((a) => a.type).toSet();
    final toUnlock = <AchievementType>[];

    if (stats.totalGames >= 1 &&
        !existing.contains(AchievementType.playedFirstGame)) {
      toUnlock.add(AchievementType.playedFirstGame);
    }
    if (stats.totalGames >= 10 &&
        !existing.contains(AchievementType.playedTenGames)) {
      toUnlock.add(AchievementType.playedTenGames);
    }
    if (stats.totalGames >= 100 &&
        !existing.contains(AchievementType.playedHundredGames)) {
      toUnlock.add(AchievementType.playedHundredGames);
    }
    if (stats.wins >= 1 && !existing.contains(AchievementType.firstWin)) {
      toUnlock.add(AchievementType.firstWin);
    }
    if (stats.wins >= 10 && !existing.contains(AchievementType.tenWins)) {
      toUnlock.add(AchievementType.tenWins);
    }
    if (stats.wins >= 50 && !existing.contains(AchievementType.fiftyWins)) {
      toUnlock.add(AchievementType.fiftyWins);
    }
    if (stats.wins >= 100 && !existing.contains(AchievementType.hundredWins)) {
      toUnlock.add(AchievementType.hundredWins);
    }
    if (stats.bestStreak >= 5 &&
        !existing.contains(AchievementType.winStreak5)) {
      toUnlock.add(AchievementType.winStreak5);
    }
    if (stats.bestStreak >= 10 &&
        !existing.contains(AchievementType.winStreak10)) {
      toUnlock.add(AchievementType.winStreak10);
    }

    for (final type in toUnlock) {
      final achievement = Achievement(
        type: type,
        unlockedAt: DateTime.now(),
      );
      await _firebaseService.addAchievement(_user!.uid, achievement);
    }

    if (toUnlock.isNotEmpty) {
      await loadUser(_user!.uid);
    }
  }

  void clear() {
    _user = null;
    _leaderboard = [];
    _friends = [];
    notifyListeners();
  }
}
