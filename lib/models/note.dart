import 'package:cloud_firestore/cloud_firestore.dart';

class Note {
  Note({
    required this.id,
    required this.title,
    required this.text,
    this.createdAt,
  });

  final String id;
  final String title;
  final String text;
  final DateTime? createdAt;

  factory Note.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final ts = data['createdAt'];
    DateTime? at;
    if (ts is Timestamp) {
      at = ts.toDate();
    }
    return Note(
      id: doc.id,
      title: data['title'] as String? ?? '',
      text: data['text'] as String? ?? '',
      createdAt: at,
    );
  }
}
