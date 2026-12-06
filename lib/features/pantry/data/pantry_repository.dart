import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/data/auth_repository.dart';
import '../../catalog/domain/ingredient.dart';
import '../domain/pantry_item.dart';

/// Pantry stored in `users/{uid}/pantry/{ingredientId}`.
class PantryRepository {
  PantryRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _pantry(String uid) =>
      _firestore.collection('users').doc(uid).collection('pantry');

  Stream<List<PantryItem>> watchPantry(String uid) =>
      _pantry(uid).snapshots().map(
        (snapshot) => snapshot.docs.map((doc) {
          final data = Map<String, dynamic>.of(doc.data());
          final addedAt = data['addedAt'];
          data['addedAt'] = addedAt is Timestamp ? addedAt.toDate() : null;
          return PantryItem.fromJson(data);
        }).toList(),
      );

  /// The ingredient id is the document id, so duplicates are impossible.
  Future<void> add(String uid, Ingredient ingredient) {
    final item = PantryItem(
      ingredientId: ingredient.id,
      name: ingredient.name,
      category: ingredient.category,
      addedAt: DateTime.now(),
    );
    return _pantry(uid)
        .doc(ingredient.id)
        .set({...item.toJson(), 'addedAt': Timestamp.fromDate(item.addedAt)});
  }

  Future<void> remove(String uid, String ingredientId) =>
      _pantry(uid).doc(ingredientId).delete();
}

final firestoreProvider = Provider<FirebaseFirestore>(
  (ref) => FirebaseFirestore.instance,
);

final pantryRepositoryProvider = Provider<PantryRepository>(
  (ref) => PantryRepository(ref.watch(firestoreProvider)),
);

final pantryItemsProvider = StreamProvider<List<PantryItem>>((ref) {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null) return Stream.value(const []);
  return ref.watch(pantryRepositoryProvider).watchPantry(uid);
});

final pantryIdsProvider = Provider<Set<String>>(
  (ref) => (ref.watch(pantryItemsProvider).value ?? const [])
      .map((item) => item.ingredientId)
      .toSet(),
);
