import 'package:eafind/utility/region.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

// Formats a price field as you type ("Br 25,000" / "$1,200"). The upload
// forms strip everything but digits before saving, so the symbol is display
// only. `state` is the listing's region; without it the user's region is used.
class CurrencyInputFormatter extends TextInputFormatter {
  final String? state;
  CurrencyInputFormatter({this.state});

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    // 1. If the field is cleared, return empty
    if (newValue.text.isEmpty) {
      return newValue.copyWith(text: '');
    }

    // 2. Strip everything that isn't a digit
    String newText = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');

    // 3. Convert to a number (handling potential empty strings after stripping)
    double value = double.parse(newText.isEmpty ? '0' : newText);

    // 4. Format the number with the region's currency symbol
    final formatter = NumberFormat.currency(
      locale: 'en_US',
      symbol: countryInfoFor(state).symbol,
      decimalDigits: 0,
    );

    String formatted = formatter.format(value);

    // 5. Return the new value and keep the cursor at the end
    return newValue.copyWith(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
