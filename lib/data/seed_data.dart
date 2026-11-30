import '../models/food_item.dart';

/// Menu loaded into the database the first time the app is opened.
const List<FoodItem> seedMenu = [
  // Waffles
  FoodItem(name: 'Classic Belgian Waffle', priceCents: 799),
  FoodItem(name: 'Strawberry Cream Waffle', priceCents: 1049),
  FoodItem(name: 'Chicken & Waffles', priceCents: 1499),
  FoodItem(name: 'Nutella Banana Waffle', priceCents: 1099),
  FoodItem(name: 'Blueberry Waffle', priceCents: 949),
  FoodItem(name: 'Cinnamon Sugar Waffle', priceCents: 849),
  FoodItem(name: 'Waffle Breakfast Sandwich', priceCents: 1199),

  // Pancakes
  FoodItem(name: 'Buttermilk Pancakes', priceCents: 899),
  FoodItem(name: 'Blueberry Pancakes', priceCents: 999),
  FoodItem(name: 'Chocolate Chip Pancakes', priceCents: 999),
  FoodItem(name: 'Banana Walnut Pancakes', priceCents: 1049),
  FoodItem(name: 'Strawberry Cream Pancakes', priceCents: 1099),
  FoodItem(name: 'Lemon Ricotta Pancakes', priceCents: 1149),
  FoodItem(name: 'Pancakes & Bacon', priceCents: 1249),
  FoodItem(name: 'Short Stack (2 pc)', priceCents: 599),

  // Drinks
  FoodItem(name: 'Iced Coffee', priceCents: 399),
  FoodItem(name: 'Hot Chocolate', priceCents: 349),
  FoodItem(name: 'Vanilla Latte', priceCents: 499),
  FoodItem(name: 'Fresh Orange Juice', priceCents: 429),
  FoodItem(name: 'Strawberry Milkshake', priceCents: 649),
];
