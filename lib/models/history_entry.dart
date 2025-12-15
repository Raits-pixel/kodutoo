class HistoryEntry {
  final int? id;
  final String line;       // nt "4 × 5 = 20"
  final String createdAt;  // nt "2025-12-15 14:30"

  HistoryEntry({
    this.id,
    required this.line,
    required this.createdAt,
  });

  Map<String, Object?> toMap() => {
    'id': id,
    'line': line,
    'created_at': createdAt,
  };

  static HistoryEntry fromMap(Map<String, Object?> map) => HistoryEntry(
    id: map['id'] as int?,
    line: map['line'] as String,
    createdAt: map['created_at'] as String,
  );
}
