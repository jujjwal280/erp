import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';

// ── Auth state stream ─────────────────────────────────────────────────────────
final authStateProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});

// ── Current UserModel (fetched once on login) ─────────────────────────────────
class UserNotifier extends StateNotifier<AsyncValue<UserModel?>> {
  UserNotifier() : super(const AsyncValue.loading()) {
    _init();
  }

  void _init() {
    FirebaseAuth.instance.authStateChanges().listen((user) async {
      if (user == null) {
        state = const AsyncValue.data(null);
        return;
      }
      await fetchUser(user.uid);
    });
  }

  Future<void> fetchUser(String uid) async {
    try {
      state = const AsyncValue.loading();
      final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
      if (doc.exists) {
        state = AsyncValue.data(UserModel.fromMap(uid, doc.data()!));
      } else {
        state = const AsyncValue.data(null);
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updatePhotoUrl(String url) async {
    final user = state.valueOrNull;
    if (user == null) return;
    await FirebaseFirestore.instance.collection('users').doc(user.uid).update({'photoUrl': url});
    state = AsyncValue.data(user.copyWith(photoUrl: url));
  }

  void clear() => state = const AsyncValue.data(null);
}

final userProvider = StateNotifierProvider<UserNotifier, AsyncValue<UserModel?>>((ref) {
  return UserNotifier();
});

// Convenience — throws if not logged in
final currentUserProvider = Provider<UserModel>((ref) {
  return ref.watch(userProvider).requireValue!;
});

// ── Theme provider ─────────────────────────────────────────────────────────────
final isDarkModeProvider = StateProvider<bool>((ref) => true);