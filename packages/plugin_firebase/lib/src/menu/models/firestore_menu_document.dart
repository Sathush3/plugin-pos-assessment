/// A single raw Firestore document in the `menu_items` collection.
///
/// Kept deliberately dumb: it carries the document ID and the raw data map so
/// the service can pass snapshots to the mapper without exposing Firestore SDK
/// types through the service/repository boundary (which keeps the repository
/// unit-testable with a fake service).
class FirestoreMenuDocument {
  const FirestoreMenuDocument({required this.id, required this.data});

  /// Firestore document ID (never a field in the document map).
  final String id;

  /// Raw Firestore field map.
  final Map<String, dynamic> data;
}
