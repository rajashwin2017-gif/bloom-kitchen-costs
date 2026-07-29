/// Mirrors `Unit` in src/types/restaurant.ts and the `ingredient_unit`
/// Postgres enum.
enum Unit { kg, g, litre, ml, piece }

extension UnitJson on Unit {
  String get value => name;

  static Unit fromString(String value) {
    return Unit.values.firstWhere(
      (u) => u.name == value,
      orElse: () => Unit.kg,
    );
  }
}
