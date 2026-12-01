import 'package:material_ui/material_ui.dart';

import '../models/food_item.dart';
import '../utils/formatters.dart';

/// Screen for adding a new menu item, or editing [item] if one is given.
/// Returns the filled-in item when Done is tapped.
class FoodItemScreen extends StatefulWidget {
  const FoodItemScreen({super.key, this.item});

  final FoodItem? item;

  @override
  State<FoodItemScreen> createState() => _FoodItemScreenState();
}

class _FoodItemScreenState extends State<FoodItemScreen> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  String? _nameError;
  String? _priceError;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    if (item != null) {
      _nameController.text = item.name;
      _priceController.text = centsToText(item.priceCents);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _done() {
    final name = _nameController.text.trim();
    final price = parseCents(_priceController.text);

    setState(() {
      _nameError = name.isEmpty ? 'Name is required' : null;
      _priceError = (price == null || price == 0) ? 'Enter a valid price' : null;
    });
    if (_nameError != null || _priceError != null) {
      return;
    }

    final item = FoodItem(id: widget.item?.id, name: name, priceCents: price!);
    Navigator.pop(context, item);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.item == null ? 'Add Item' : 'Edit Item')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Name',
                border: const OutlineInputBorder(),
                errorText: _nameError,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _priceController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Price',
                prefixText: '\$',
                border: const OutlineInputBorder(),
                errorText: _priceError,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _done, child: const Text('Done')),
          ],
        ),
      ),
    );
  }
}
