import 'package:eafind/models/states_model.dart';

// Every location picker in the app (signup, profile, uploads, filters,
// Explore Area) reads this list. Region names are stored as-is in the
// database, so rename one only together with a data migration.
//
// Ethiopia: the regional states and the two chartered cities. Addis Ababa
// lists its sub-cities; the regions list their main cities and towns.
// Somalia: Banadir (Mogadishu districts), the federal member states and
// Somaliland, with their main cities and towns.
const String kEthiopia = 'Ethiopia';
const String kSomalia = 'Somalia';

List<StatesModel> allStatesAndCities = [
  // ---------------- Ethiopia ----------------
  StatesModel(state: "Addis Ababa", country: kEthiopia, areas: [
    "Addis Ketema",
    "Akaky Kaliti",
    "Arada",
    "Bole",
    "Gullele",
    "Kirkos",
    "Kolfe Keranio",
    "Lemi Kura",
    "Lideta",
    "Nifas Silk-Lafto",
    "Yeka"
  ]),
  StatesModel(state: "Dire Dawa", country: kEthiopia, areas: [
    "Dire Dawa City",
    "Dire Dawa Rural"
  ]),
  StatesModel(state: "Afar Region", country: kEthiopia, areas: [
    "Semera",
    "Abala",
    "Asaita",
    "Awash",
    "Dubti",
    "Gewane",
    "Logiya",
    "Mille"
  ]),
  StatesModel(state: "Amhara Region", country: kEthiopia, areas: [
    "Bahir Dar",
    "Bati",
    "Debre Birhan",
    "Debre Markos",
    "Debre Tabor",
    "Dessie",
    "Finote Selam",
    "Gondar",
    "Injibara",
    "Kobo",
    "Kombolcha",
    "Lalibela",
    "Sekota",
    "Woldia"
  ]),
  StatesModel(state: "Benishangul-Gumuz Region", country: kEthiopia, areas: [
    "Assosa",
    "Bambasi",
    "Gilgel Beles",
    "Kamashi",
    "Menge"
  ]),
  StatesModel(state: "Central Ethiopia Region", country: kEthiopia, areas: [
    "Butajira",
    "Durame",
    "Halaba Kulito",
    "Hosaena",
    "Shinshicho",
    "Welkite",
    "Worabe"
  ]),
  StatesModel(state: "Gambela Region", country: kEthiopia, areas: [
    "Gambela",
    "Abobo",
    "Dimma",
    "Gog",
    "Itang",
    "Jor",
    "Lare"
  ]),
  StatesModel(state: "Harari Region", country: kEthiopia, areas: [
    "Harar",
    "Aboker",
    "Amir Nur",
    "Dire Teyara",
    "Erer",
    "Hakim",
    "Jinela",
    "Shenkor",
    "Sofi"
  ]),
  StatesModel(state: "Oromia Region", country: kEthiopia, areas: [
    "Adama",
    "Ambo",
    "Asella",
    "Batu (Ziway)",
    "Bishoftu",
    "Burayu",
    "Chiro",
    "Dukem",
    "Fiche",
    "Gelan",
    "Holeta",
    "Jimma",
    "Legetafo",
    "Metu",
    "Modjo",
    "Nekemte",
    "Robe",
    "Sebeta",
    "Shashamane",
    "Sululta",
    "Woliso"
  ]),
  StatesModel(state: "Sidama Region", country: kEthiopia, areas: [
    "Hawassa",
    "Aleta Wendo",
    "Bensa",
    "Hula",
    "Leku",
    "Wondo Genet",
    "Yirgalem"
  ]),
  StatesModel(state: "Somali Region", country: kEthiopia, areas: [
    "Jijiga",
    "Degehabur",
    "Dolo Ado",
    "Gode",
    "Kebri Beyah",
    "Kebri Dahar",
    "Shilavo",
    "Togochale",
    "Warder"
  ]),
  StatesModel(state: "South Ethiopia Region", country: kEthiopia, areas: [
    "Arba Minch",
    "Areka",
    "Boditi",
    "Dilla",
    "Jinka",
    "Karat (Konso)",
    "Sawla",
    "Wolaita Sodo",
    "Yirgachefe"
  ]),
  StatesModel(state: "South West Ethiopia Region", country: kEthiopia, areas: [
    "Bonga",
    "Ameya",
    "Masha",
    "Mizan-Aman",
    "Tarcha",
    "Tepi"
  ]),
  StatesModel(state: "Tigray Region", country: kEthiopia, areas: [
    "Mekelle",
    "Adigrat",
    "Adwa",
    "Alamata",
    "Axum",
    "Humera",
    "Maychew",
    "Shire",
    "Wukro"
  ]),

  // ---------------- Somalia ----------------
  StatesModel(state: "Banadir (Mogadishu)", country: kSomalia, areas: [
    "Abdiaziz",
    "Bondhere",
    "Daynile",
    "Dharkenley",
    "Garasbaley",
    "Gubadley",
    "Hamar Jajab",
    "Hamar Weyne",
    "Hawl Wadag",
    "Heliwa",
    "Hodan",
    "Kaaran",
    "Kahda",
    "Shangani",
    "Shibis",
    "Waberi",
    "Wadajir",
    "Wardhigley",
    "Yaqshid"
  ]),
  StatesModel(state: "Galmudug", country: kSomalia, areas: [
    "Dhusamareb",
    "Abudwak",
    "Adado",
    "Balanbale",
    "Galkayo South",
    "Guriel",
    "Harardhere",
    "Hobyo"
  ]),
  StatesModel(state: "Hirshabelle", country: kSomalia, areas: [
    "Jowhar",
    "Adale",
    "Balcad",
    "Beledweyne",
    "Bulo Burte",
    "Jalalaqsi",
    "Mahaday"
  ]),
  StatesModel(state: "Jubaland", country: kSomalia, areas: [
    "Kismayo",
    "Afmadow",
    "Bardhere",
    "Beled Hawo",
    "Bu'ale",
    "Dolow",
    "Garbaharey",
    "Jamame",
    "Luuq"
  ]),
  StatesModel(state: "Puntland", country: kSomalia, areas: [
    "Garowe",
    "Bandarbeyla",
    "Bosaso",
    "Burtinle",
    "Dangorayo",
    "Eyl",
    "Galkayo North",
    "Iskushuban",
    "Qardho"
  ]),
  StatesModel(state: "South West State", country: kSomalia, areas: [
    "Baidoa",
    "Afgooye",
    "Barawe",
    "Buurhakaba",
    "Diinsoor",
    "Hudur",
    "Marka",
    "Qoryooley",
    "Wajid",
    "Wanlaweyn"
  ]),
  StatesModel(state: "Somaliland", country: kSomalia, areas: [
    "Hargeisa",
    "Baki",
    "Berbera",
    "Borama",
    "Burao",
    "Erigavo",
    "Gabiley",
    "Oodweyne",
    "Sheikh",
    "Zeila"
  ]),
];

/// The country a region belongs to, or null for an unknown / legacy value.
String? countryOfState(String? state) {
  if (state == null) return null;
  final s = state.trim().toLowerCase();
  for (final r in allStatesAndCities) {
    if (r.state.toLowerCase() == s) return r.country;
  }
  return null;
}
