import 'package:material_ui/material_ui.dart';

import '../data/database_helper.dart';
import '../models/food_item.dart';
import '../utils/formatters.dart';
import '../widgets/confirm_dialog.dart';
import 'food_item_screen.dart';

/// Lists every menu item. Tap to edit, hold to delete, + to add.
class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  List<FoodItem> _items = [];

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    final items = await DatabaseHelper.instance.getFoodItems();
    setState(() {
      _items = items;
    });
  }

  Future<void> _addItem() async {
    final item = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const FoodItemScreen()),
    );
    if (item is FoodItem) {
      await DatabaseHelper.instance.insertFoodItem(item);
      await _loadItems();
    }
  }

  Future<void> _editItem(FoodItem item) async {
    final updated = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => FoodItemScreen(item: item)),
    );
    if (updated is FoodItem) {
      await DatabaseHelper.instance.updateFoodItem(updated);
      await _loadItems();
    }
  }

  Future<void> _deleteItem(FoodItem item) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Delete item?',
      message: 'Remove "${item.name}" from the menu? It will also be removed from saved plans.',
    );
    if (!confirmed) return;

    await DatabaseHelper.instance.deleteFoodItem(item.id!);
    await _loadItems();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Menu')),
      floatingActionButton: FloatingActionButton(
        onPressed: _addItem,
        child: const Icon(Icons.add),
      ),
      body: _items.isEmpty
          ? const Center(child: Text('No items on the menu yet.'))
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 80),
              itemCount: _items.length,
              itemBuilder: (context, index) {
                final item = _items[index];
                return ListTile(
                  leading: const Icon(Icons.bakery_dining),
                  title: Text(item.name),
                  subtitle: Text(formatMoney(item.priceCents)),
                  onTap: () => _editItem(item),
                  onLongPress: () => _deleteItem(item),
                );
              },
            ),
    );
  }
}
