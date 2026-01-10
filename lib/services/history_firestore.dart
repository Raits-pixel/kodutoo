import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/history_entry.dart';

class HistoryFirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _uid {
    final u = _auth.currentUser;
    if (u == null) throw StateError('User not signed in');
    return u.uid;
  }

  CollectionReference<Map<String, dynamic>> _col() {
    // users/{uid}/history/{doc}
    return _db.collection('users').doc(_uid).collection('history');
  }

  Future<void> addLine(String line) async {
    final now = DateTime.now();
    await _col().add({
      'line': line,
      'created_at': now.toIso8601String(),
      'created_at_ts': FieldValue.serverTimestamp(),
    });
  }

  Future<List<HistoryEntry>> getAll() async {
    final snap = await _col()
        .orderBy('created_at_ts', descending: true)
        .get();

    return snap.docs
        .map((d) => HistoryEntry.fromFirestore(id: d.id, data: d.data()))
        .toList();
  }

  Future<void> deleteByDocId(String docId) async {
    await _col().doc(docId).delete();
  }

  Future<void> clear() async {
    final snap = await _col().get();
    for (final doc in snap.docs) {
      await doc.reference.delete();
    }
  }
}
