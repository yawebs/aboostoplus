// A top-level region (Ethiopian region / chartered city, or Somali federal
// member state) and the cities, sub-cities or districts inside it.
// `state` keeps its old name because it is what's stored in the database
// (users.uState, houses.hLocation).
class StatesModel {
  String state;
  String country;
  List areas;
  StatesModel({required this.state, required this.country, required this.areas});
}
