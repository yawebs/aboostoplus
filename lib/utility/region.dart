import 'package:eafind/utility/states_data.dart';
import 'package:intl/intl.dart';

// Country-specific bits the app needs once it knows where something is:
// the currency a price is shown and charged in, and the dialling code for
// call buttons. A listing's country comes from its region (hLocation);
// anything without one (dashboards, forms before a region is picked) uses
// the signed-in user's region, then Ethiopia.
class CountryInfo {
  final String name;
  final String dialCode;
  final String currencyCode; // ISO 4217
  final String symbol;
  const CountryInfo(this.name, this.dialCode, this.currencyCode, this.symbol);
}

const CountryInfo ethiopiaInfo = CountryInfo(kEthiopia, '+251', 'ETB', 'Br ');
const CountryInfo somaliaInfo = CountryInfo(kSomalia, '+252', 'USD', '\$');

/// The signed-in user's region. Kept in sync by UsermodelProvider.
String? currentUserState;

CountryInfo countryInfoFor(String? state) {
  final country = countryOfState(state) ?? countryOfState(currentUserState);
  return country == kSomalia ? somaliaInfo : ethiopiaInfo;
}

/// "Br 12,500" / "$1,250". `compact` gives "Br 1.2M" / "$12K".
String formatPrice(num? value, {String? state, bool compact = false}) {
  final c = countryInfoFor(state);
  final v = value ?? 0;
  final digits = compact
      ? NumberFormat.compact().format(v)
      : NumberFormat('#,##0.##').format(v);
  return '${c.symbol}$digits';
}

/// Just the symbol, trimmed, for field labels like "Price (Br)".
String currencySymbol({String? state}) => countryInfoFor(state).symbol.trim();

/// A number the dialler can call: keeps numbers already in +format, turns
/// "0911 234 567" into "+251911234567" for an Ethiopian listing.
String dialable(String phone, {String? state}) {
  var p = phone.replaceAll(RegExp(r'[\s\-()]'), '');
  if (p.startsWith('+')) return p;
  if (p.startsWith('00')) return '+${p.substring(2)}';
  final code = countryInfoFor(state).dialCode;
  final bare = code.substring(1);
  if (p.startsWith(bare) && p.length > bare.length + 7) return '+$p';
  if (p.startsWith('0')) p = p.substring(1);
  return '$code$p';
}
