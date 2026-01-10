import '../models/history_entry.dart';
import '../services/history_firestore.dart';

class HistoryController {
  final HistoryFirestoreService _fs = HistoryFirestoreService();

  Future<void> add(String line) async {
    await _fs.addLine(line);
  }

  Future<List<HistoryEntry>> getAll() async {
    return _fs.getAll();
  }

  Future<void> clear() async {
    await _fs.clear();
  }

  Future<void> delete(HistoryEntry entry) async {
    final id = entry.id;
    if (id == null) return; // kui mingil põhjusel pole id-d
    await _fs.deleteByDocId(id);
  }
}
