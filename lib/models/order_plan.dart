import 'food_item.dart';

/// The items picked for one day, along with the spending target for that day.
class OrderPlan {
  const OrderPlan({
    this.id,
    required this.date,
    required this.targetCents,
    required this.items,
  });

  final int? id;
  final DateTime date;
  final int targetCents;
  final List<FoodItem> items;

  int get totalCents => items.fold(0, (sum, item) => sum + item.priceCents);
}
