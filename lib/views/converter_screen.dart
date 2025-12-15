import 'package:flutter/material.dart';
import '../models/converter_model.dart';
import '../controllers/converter_controller.dart';

class ConverterScreen extends StatefulWidget {
  const ConverterScreen({super.key});

  @override
  State<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends State<ConverterScreen> {
  late final ConverterController _controller;
  late final TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    _controller = ConverterController(ConverterModel());
    _textController = TextEditingController(text: _controller.kmInput);
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,

        // ✅ Back nupp kindlalt olemas
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back',
          onPressed: () => Navigator.pop(context),
        ),

        title: const Text('Km → Mile'),

        // ✅ Lisa ka “tagasi kalkulaatorisse” nupp (valikuline, aga mugav)
        actions: [
          IconButton(
            tooltip: 'Back to calculator',
            icon: const Icon(Icons.calculate),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _textController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Kilometers (km)',
                border: OutlineInputBorder(),
              ),
              onChanged: (v) {
                setState(() => _controller.setKm(v));
              },
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${_controller.milesOutput} miles',
                style: const TextStyle(fontSize: 24, color: Colors.white),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () {
                setState(() {
                  _controller.clear();
                  _textController.text = '';
                });
              },
              child: const Text('Clear'),
            ),
          ],
        ),
      ),
    );
  }
}
