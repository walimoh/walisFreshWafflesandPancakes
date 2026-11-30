/// A menu item. Prices are stored in cents to avoid rounding errors.
class FoodItem {
  const FoodItem({this.id, required this.name, required this.priceCents});

  final int? id;
  final String name;
  final int priceCents;

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'price_cents': priceCents,
    };
  }

  factory FoodItem.fromMap(Map<String, Object?> map) {
    return FoodItem(
      id: map['id'] as int,
      name: map['name'] as String,
      priceCents: map['price_cents'] as int,
    );
  }
}
