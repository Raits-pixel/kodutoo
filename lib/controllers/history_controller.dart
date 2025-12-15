import '../models/history_entry.dart';
import '../services/history_db.dart';

class HistoryController {
  final HistoryDb _db = HistoryDb.instance;

  Future<List<HistoryEntry>> loadHistory() async {
    return _db.getAll();
  }

  Future<void> addLine(String line) async {
    final entry = HistoryEntry(
      line: line,
      createdAt: _nowString(),
    );
    await _db.insert(entry);
  }

  Future<void> clearAll() async {
    await _db.clear();
  }

  Future<void> deleteEntry(int id) async {
    await _db.deleteById(id);
  }

  String _nowString() {
    final dt = DateTime.now();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${dt.year}-${two(dt.month)}-${two(dt.day)} ${two(dt.hour)}:${two(dt.minute)}';
  }
}
