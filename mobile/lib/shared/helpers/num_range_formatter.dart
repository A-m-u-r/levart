import 'package:flutter/services.dart';

class NumRangeFormatter extends TextInputFormatter {
  final double minValue, maxValue;

  NumRangeFormatter({required this.maxValue, required, required this.minValue});

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text == '') {
      return newValue;
    } else if (int.parse(newValue.text) < minValue) {
      return const TextEditingValue().copyWith(text: minValue.toInt().toString());
    } else {
      return int.parse(newValue.text) > maxValue ? oldValue : newValue;
    }
  }
}
