import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

class FirebaseUserScope {
  const FirebaseUserScope({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
    String? Function()? currentUserIdProvider,
  })  : _firestore = firestore,
        _auth = auth,
        _currentUserIdProvider = currentUserIdProvider;

  final FirebaseFirestore? _firestore;
  final FirebaseAuth? _auth;
  final String? Function()? _currentUserIdProvider;

  String? get currentUserId {
    final provider = _currentUserIdProvider;
    if (provider != null) return provider();

    final auth = _auth;
    if (auth != null) return auth.currentUser?.uid;
    if (Firebase.apps.isEmpty) return null;
    return FirebaseAuth.instance.currentUser?.uid;
  }

  FirebaseFirestore? get firestore {
    if (_firestore != null) return _firestore;
    if (Firebase.apps.isEmpty) return null;
    return FirebaseFirestore.instance;
  }

  CollectionReference<Map<String, dynamic>> collection(
    String userId,
    String collectionName,
  ) {
    final database = firestore;
    if (database == null) {
      throw StateError(
        'Firebase must be initialized before accessing user data.',
      );
    }

    return database.collection('users').doc(userId).collection(collectionName);
  }
}
