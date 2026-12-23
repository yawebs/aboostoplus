import 'package:eafind/utility/region.dart';
import 'package:eafind/utility/states_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() => currentUserState = null);

  test('regions map to their country', () {
    expect(countryOfState('Addis Ababa'), kEthiopia);
    expect(countryOfState('Somali Region'), kEthiopia); // Ethiopia's region
    expect(countryOfState('Somaliland'), kSomalia);
    expect(countryOfState('banadir (mogadishu)'), kSomalia);
    expect(countryOfState('Lagos State'), isNull);
  });

  test('prices use the listing country', () {
    expect(formatPrice(25000, state: 'Addis Ababa'), 'Br 25,000');
    expect(formatPrice(1200, state: 'Puntland'), '\$1,200');
    expect(formatPrice(1500000, state: 'Oromia Region', compact: true), 'Br 1.5M');
  });

  test('without a listing region, the user region decides', () {
    expect(formatPrice(10), 'Br 10'); // nobody signed in -> Ethiopia
    currentUserState = 'Somaliland';
    expect(formatPrice(10), '\$10');
    expect(formatPrice(10, state: 'Sidama Region'), 'Br 10');
  });

  test('phone numbers get the right country code', () {
    expect(dialable('0911 234 567', state: 'Addis Ababa'), '+251911234567');
    expect(dialable('615123456', state: 'Banadir (Mogadishu)'), '+252615123456');
    expect(dialable('+251911234567', state: 'Puntland'), '+251911234567');
    expect(dialable('251911234567', state: 'Addis Ababa'), '+251911234567');
    expect(dialable('00252615123456'), '+252615123456');
  });
}
