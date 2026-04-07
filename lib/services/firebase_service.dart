import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';

import '../models/game.dart';
import '../models/user.dart';

/// Core Firebase service for Firestore and Realtime Database operations.
class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseDatabase _database = FirebaseDatabase.instance;

  // ─── User Profile ───────────────────────────────────────────────

  Future<void> createUserProfile(AppUser user) async {
    await _firestore
        .collection('users')
        .doc(user.uid)
        .set(user.toJson());
  }

  Future<AppUser?> getUserProfile(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    return AppUser.fromJson(doc.data()!);
  }

  Future<void> updateUserProfile(AppUser user) async {
    await _firestore
        .collection('users')
        .doc(user.uid)
        .update(user.toJson());
  }

  Future<void> deleteUserProfile(String uid) async {
    await _firestore.collection('users').doc(uid).delete();
  }

  Stream<AppUser?> userProfileStream(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .snapshots()
        .map((snap) => snap.exists ? AppUser.fromJson(snap.data()!) : null);
  }

  Future<void> updateOnlineStatus(String uid, {required bool isOnline}) async {
    await _firestore.collection('users').doc(uid).update({
      'isOnline': isOnline,
      'lastSeen': DateTime.now().toIso8601String(),
    });
  }

  // ─── Game Data ───────────────────────────────────────────────────

  Future<void> saveGame(Game game) async {
    await _firestore
        .collection('games')
        .doc(game.id)
        .set(game.toJson());
  }

  Future<Game?> getGame(String gameId) async {
    final doc = await _firestore.collection('games').doc(gameId).get();
    if (!doc.exists) return null;
    return Game.fromJson(doc.data()!);
  }

  Future<List<Game>> getUserGames(String userId) async {
    final query = await _firestore
        .collection('games')
        .where('players', arrayContains: {'id': userId})
        .orderBy('createdAt', descending: true)
        .limit(20)
        .get();
    return query.docs.map((d) => Game.fromJson(d.data())).toList();
  }

  // ─── Ratings ────────────────────────────────────────────────────

  Future<List<AppUser>> getTopPlayers({int limit = 50}) async {
    final query = await _firestore
        .collection('users')
        .orderBy('rating', descending: true)
        .limit(limit)
        .get();
    return query.docs.map((d) => AppUser.fromJson(d.data())).toList();
  }

  Future<void> updateRating(String uid, int newRating) async {
    await _firestore.collection('users').doc(uid).update({
      'rating': newRating,
    });
  }

  // ─── Realtime multiplayer ────────────────────────────────────────

  DatabaseReference activeGameRef(String gameId) {
    return _database.ref('active_games/$gameId');
  }

  DatabaseReference lobbyRef() {
    return _database.ref('lobby');
  }

  Future<void> createActiveGame(Game game) async {
    await activeGameRef(game.id).set(game.toJson());
  }

  Future<void> updateActiveGame(Game game) async {
    await activeGameRef(game.id).update(game.toJson());
  }

  Stream<Game?> activeGameStream(String gameId) {
    return activeGameRef(gameId).onValue.map((event) {
      final data = event.snapshot.value;
      if (data == null) return null;
      return Game.fromJson(Map<String, dynamic>.from(data as Map));
    });
  }

  Future<void> removeActiveGame(String gameId) async {
    await activeGameRef(gameId).remove();
  }

  // ─── Friends ────────────────────────────────────────────────────

  Future<List<AppUser>> getFriends(List<String> friendIds) async {
    if (friendIds.isEmpty) return [];
    final futures = friendIds
        .map((id) => _firestore.collection('users').doc(id).get())
        .toList();
    final docs = await Future.wait(futures);
    return docs
        .where((d) => d.exists)
        .map((d) => AppUser.fromJson(d.data()!))
        .toList();
  }

  Future<void> addFriend(String userId, String friendId) async {
    await _firestore.collection('users').doc(userId).update({
      'friendIds': FieldValue.arrayUnion([friendId]),
    });
  }

  Future<void> removeFriend(String userId, String friendId) async {
    await _firestore.collection('users').doc(userId).update({
      'friendIds': FieldValue.arrayRemove([friendId]),
    });
  }

  // ─── Statistics update ───────────────────────────────────────────

  Future<void> updateStats(String uid, GameStats stats) async {
    await _firestore.collection('users').doc(uid).update({
      'stats': stats.toJson(),
    });
  }

  Future<void> addAchievement(String uid, Achievement achievement) async {
    await _firestore.collection('users').doc(uid).update({
      'achievements': FieldValue.arrayUnion([achievement.toJson()]),
    });
  }
}
