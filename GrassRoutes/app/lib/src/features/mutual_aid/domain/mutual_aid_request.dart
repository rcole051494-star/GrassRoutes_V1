import 'package:cloud_firestore/cloud_firestore.dart';

class MutualAidRequest {
  final String id;
  final String authorId;
  final String authorName; // e.g. "A Neighbor in South Philly"
  final String title;
  final String description;
  final double goalAmount;
  final double raisedAmount;
  final String category; // e.g. 'Groceries', 'Medical', 'Rent', 'Education'
  final DateTime createdAt;

  MutualAidRequest({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.title,
    required this.description,
    required this.goalAmount,
    required this.raisedAmount,
    required this.category,
    required this.createdAt,
  });

  factory MutualAidRequest.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;
    if (data == null) {
      throw StateError('Missing data for MutualAidRequest');
    }
    return MutualAidRequest(
      id: doc.id,
      authorId: data['authorId'] ?? '',
      authorName: data['authorName'] ?? 'Anonymous Neighbor',
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      goalAmount: (data['goalAmount'] ?? 0.0).toDouble(),
      raisedAmount: (data['raisedAmount'] ?? 0.0).toDouble(),
      category: data['category'] ?? 'Other',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'authorId': authorId,
      'authorName': authorName,
      'title': title,
      'description': description,
      'goalAmount': goalAmount,
      'raisedAmount': raisedAmount,
      'category': category,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  double get progress => goalAmount > 0 ? (raisedAmount / goalAmount).clamp(0.0, 1.0) : 0.0;
  bool get isFullyFunded => raisedAmount >= goalAmount;
}
