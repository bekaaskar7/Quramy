import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_profile.dart';
import '../services/user_store.dart';
import '../utils/app_failure.dart';

class ProfileRepository {
  const ProfileRepository(this._store);

  final UserStore _store;

  Stream<UserProfile> watch() => _store.user.snapshots().map((doc) {
        if (!doc.exists && doc.metadata.isFromCache) throw AppFailure.network;
        return UserProfile.fromMap(doc.data() ?? const {});
      });

  /// merge: рядом в документе лежит токен уведомлений, его стирать нельзя.
  Future<void> save(UserProfile profile) => UserStore.write(
        () => _store.user.set(profile.toMap(), SetOptions(merge: true)),
      );
}
