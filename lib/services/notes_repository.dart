import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:prakt8_shop/models/note.dart';

class NotesRepository {
  NotesRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _notes =>
      _db.collection('notes');

  Stream<List<Note>> watchNotes() {
    return _notes.snapshots().map((snap) {
      final list = snap.docs.map(Note.fromDoc).toList();
      list.sort((a, b) {
        final aa = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bb = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bb.compareTo(aa);
      });
      return list;
    });
  }

  Future<void> add({required String title, required String text}) {
    return _notes.add({
      'title': title,
      'text': text,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> update({
    required String id,
    required String title,
    required String text,
  }) {
    return _notes.doc(id).update({
      'title': title,
      'text': text,
    });
  }

  Future<void> delete(String id) => _notes.doc(id).delete();
}
