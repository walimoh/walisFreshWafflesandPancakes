import 'package:material_ui/material_ui.dart';

import '../data/database_helper.dart';
import '../models/food_item.dart';
import '../models/order_plan.dart';
import '../utils/formatters.dart';
import '../widgets/confirm_dialog.dart';

/// Builds an order plan for one day without going over the target cost.
/// If [existingPlan] is given, the screen edits that plan instead.
class OrderPlannerScreen extends StatefulWidget {
  const OrderPlannerScreen({super.key, this.existingPlan});

  final OrderPlan? existingPlan;

  @override
  State<OrderPlannerScreen> createState() => _OrderPlannerScreenState();
}

class _OrderPlannerScreenState extends State<OrderPlannerScreen> {
  final _targetController = TextEditingController();
  List<FoodItem> _menu = [];
  final List<int> _selectedIds = [];
  DateTime _date = DateTime.now();

  @override
  void initState() {
    super.initState();
    final plan = widget.existingPlan;
    if (plan != null) {
      _date = plan.date;
      _targetController.text = centsToText(plan.targetCents);
      for (final item in plan.items) {
        _selectedIds.add(item.id!);
      }
    }
    _loadMenu();
  }

  @override
  void dispose() {
    _targetController.dispose();
    super.dispose();
  }

  Future<void> _loadMenu() async {
    final items = await DatabaseHelper.instance.getFoodItems();
    setState(() {
      _menu = items;
    });
  }

  List<FoodItem> _selectedItems() {
    return _menu.where((item) => _selectedIds.contains(item.id)).toList();
  }

  int _totalCents() {
    return _selectedItems().fold(0, (sum, item) => sum + item.priceCents);
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _date = picked;
      });
    }
  }

  /// Ticks or unticks an item. Refuses any item that would go over the target.
  void _toggleItem(FoodItem item, bool checked) {
    if (!checked) {
      setState(() {
        _selectedIds.remove(item.id);
      });
      return;
    }

    final target = parseCents(_targetController.text);
    if (target == null || target == 0) {
      _showMessage('Enter a target cost first.');
      return;
    }
    if (_totalCents() + item.priceCents > target) {
      _showMessage('Adding ${item.name} would go over your target.');
      return;
    }
    setState(() {
      _selectedIds.add(item.id!);
    });
  }

  /// Checks the plan, asks before replacing another plan on the same date, then saves it.
  Future<void> _save() async {
    final target = parseCents(_targetController.text);
    if (target == null || target == 0) {
      _showMessage('Enter a valid target cost.');
      return;
    }
    if (_selectedIds.isEmpty) {
      _showMessage('Pick at least one item.');
      return;
    }
    if (_totalCents() > target) {
      _showMessage('Your total is over the target. Remove an item or raise the target.');
      return;
    }

    final existing = await DatabaseHelper.instance.getOrderPlanByDate(_date);
    if (!mounted) return;
    if (existing != null && existing.id != widget.existingPlan?.id) {
      final replace = await showConfirmDialog(
        context,
        title: 'Replace plan?',
        message: 'There is already a plan for ${formatDate(_date)}. Replace it?',
        confirmLabel: 'Replace',
      );
      if (!replace) return;
    }

    final plan = OrderPlan(
      id: widget.existingPlan?.id,
      date: _date,
      targetCents: target,
      items: _selectedItems(),
    );
    await DatabaseHelper.instance.saveOrderPlan(plan);
    if (!mounted) return;

    _showMessage('Plan saved for ${formatDate(_date)}.');
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final target = parseCents(_targetController.text) ?? 0;
    final total = _totalCents();
    final left = target - total;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existingPlan == null ? 'Plan an Order' : 'Edit Order Plan'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _targetController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Target cost for the day',
                    prefixText: '\$',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.calendar_today),
                  label: Text('Date: ${formatDate(_date)}'),
                ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            color: Theme.of(context).colorScheme.secondaryContainer,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total: ${formatMoney(total)}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(left < 0 ? 'Over by ${formatMoney(-left)}' : 'Left: ${formatMoney(left)}'),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _menu.length,
              itemBuilder: (context, index) {
                final item = _menu[index];
                return CheckboxListTile(
                  value: _selectedIds.contains(item.id),
                  onChanged: (checked) => _toggleItem(item, checked ?? false),
                  title: Text(item.name),
                  secondary: Text(formatMoney(item.priceCents)),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.save),
            label: Text(widget.existingPlan == null ? 'Save Plan' : 'Update Plan'),
          ),
        ),
      ),
    );
  }
}
