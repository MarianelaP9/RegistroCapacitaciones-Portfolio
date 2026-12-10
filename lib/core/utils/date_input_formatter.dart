import 'package:flutter/services.dart';

class DateInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    String text = newValue.text.replaceAll('/', '');
    if (text.isEmpty) return const TextEditingValue(text: '');

    if (text.length > 8) return oldValue;

    String buffer = "";
    for (int i = 0; i < text.length; i++) {
      if (i == 0 && int.parse(text[i]) > 3) return oldValue; 
      if (i == 1 && text[0] == '3' && int.parse(text[i]) > 1) return oldValue;

      if (i == 2 && int.parse(text[i]) > 1) return oldValue;
      if (i == 3 && text[2] == '1' && int.parse(text[i]) > 2) return oldValue;

      if (i == 4) {
        if (text[i] != '1' && text[i] != '2') return oldValue;
      }
      if (i == 5) {
        if (text[4] == '2' && text[i] != '0' && text[i] != '1') return oldValue;

        if (text[4] == '1' && text[i] != '9') return oldValue;
      }

      if (i == 2 || i == 4) buffer += '/';
      buffer += text[i];
    }

    return TextEditingValue(
      text: buffer,
      selection: TextSelection.collapsed(offset: buffer.length),
    );
  }
}