import '../models/converter_model.dart';

class ConverterController {
  final ConverterModel model;

  ConverterController(this.model);

  String get kmInput => model.kmInput;
  String get milesOutput => model.milesOutput;

  void setKm(String value) {
    model.kmInput = value;

    final km = double.tryParse(value.replaceAll(',', '.'));
    if (km == null) {
      model.milesOutput = '0';
      return;
    }

    final miles = km * 0.621371;
    model.milesOutput = _format(miles);
  }

  void clear() {
    model.kmInput = '';
    model.milesOutput = '0';
  }

  String _format(double v) {
    // Kui täisarv, näita ilma komata; muidu 4 kohta
    if (v % 1 == 0) return v.toInt().toString();
    return v.toStringAsFixed(4);
  }
}
