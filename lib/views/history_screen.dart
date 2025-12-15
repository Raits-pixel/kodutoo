import 'package:flutter/material.dart';
import '../controllers/history_controller.dart';
import '../models/history_entry.dart';

class HistoryScreen extends StatefulWidget {
  final HistoryController historyController;

  const HistoryScreen({super.key, required this.historyController});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late Future<List<HistoryEntry>> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.historyController.loadHistory();
  }

  void _reload() {
    setState(() {
      _future = widget.historyController.loadHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back',
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            tooltip: 'Clear history',
            icon: const Icon(Icons.delete_forever),
            onPressed: () async {
              await widget.historyController.clearAll();
              _reload();
            },
          ),
        ],
      ),
      body: FutureBuilder<List<HistoryEntry>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snapshot.data ?? [];
          if (items.isEmpty) {
            return const Center(child: Text('No history yet.'));
          }

          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final e = items[i];
              return ListTile(
                title: Text(e.line),
                subtitle: Text(e.createdAt),
                trailing: e.id == null
                    ? null
                    : IconButton(
                  tooltip: 'Delete',
                  icon: const Icon(Icons.close),
                  onPressed: () async {
                    await widget.historyController.deleteEntry(e.id!);
                    _reload();
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
