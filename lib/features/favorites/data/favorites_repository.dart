import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/data/auth_repository.dart';
import '../../catalog/domain/recipe.dart';
import '../../pantry/data/pantry_repository.dart';

class FavoriteRecipe {
  const FavoriteRecipe({
    required this.recipeId,
    required this.title,
    required this.savedAt,
  });

  final String recipeId;
  final String title;
  final DateTime savedAt;
}

/// Favorites stored in `users/{uid}/favorites/{recipeId}`.
class FavoritesRepository {
  FavoritesRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _favorites(String uid) =>
      _firestore.collection('users').doc(uid).collection('favorites');

  Stream<List<FavoriteRecipe>> watchFavorites(String uid) => _favorites(uid)
      .orderBy('savedAt', descending: true)
      .snapshots()
      .map(
        (snapshot) => snapshot.docs.map((doc) {
          final data = doc.data();
          final savedAt = data['savedAt'];
          return FavoriteRecipe(
            recipeId: data['recipeId'] as String,
            title: data['title'] as String,
            savedAt: savedAt is Timestamp ? savedAt.toDate() : DateTime.now(),
          );
        }).toList(),
      );

  Future<void> add(String uid, Recipe recipe) => _favorites(uid)
      .doc(recipe.id)
      .set({
        'recipeId': recipe.id,
        'title': recipe.title,
        'savedAt': Timestamp.now(),
      });

  Future<void> remove(String uid, String recipeId) =>
      _favorites(uid).doc(recipeId).delete();
}

final favoritesRepositoryProvider = Provider<FavoritesRepository>(
  (ref) => FavoritesRepository(ref.watch(firestoreProvider)),
);

final favoritesProvider = StreamProvider<List<FavoriteRecipe>>((ref) {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null) return Stream.value(const []);
  return ref.watch(favoritesRepositoryProvider).watchFavorites(uid);
});

final favoriteIdsProvider = Provider<Set<String>>(
  (ref) => (ref.watch(favoritesProvider).value ?? const [])
      .map((favorite) => favorite.recipeId)
      .toSet(),
);
