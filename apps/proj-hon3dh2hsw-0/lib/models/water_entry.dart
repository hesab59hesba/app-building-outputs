/// A single logged drink.
class WaterEntry {
  const WaterEntry({
    required this.drinkTypeId,
    required this.amountMl,
    required this.hydrationMl,
    required this.time,
  });

  final String drinkTypeId;
  final int amountMl;

  /// Volume that counts toward hydration after applying the drink factor.
  final int hydrationMl;
  final DateTime time;
}
