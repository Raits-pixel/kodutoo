class HistoryEntry {
  final String? id; // Firestore doc id
  final String line;
  final String createdAt; // ISO string või inimloetav

  HistoryEntry({
    required this.id,
    required this.line,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
    'line': line,
    'created_at': createdAt,
  };

  factory HistoryEntry.fromFirestore({
    required String id,
    required Map<String, dynamic> data,
  }) {
    return HistoryEntry(
      id: id,
      line: (data['line'] ?? '') as String,
      createdAt: (data['created_at'] ?? '') as String,
    );
  }
}
