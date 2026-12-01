import 'package:material_ui/material_ui.dart';

import '../data/database_helper.dart';
import '../models/food_item.dart';
import '../models/order_plan.dart';
import '../utils/formatters.dart';
import '../widgets/confirm_dialog.dart';

/// Builds an order plan for a day without going over the target cost.
class OrderPlannerScreen extends StatefulWidget {
  const OrderPlannerScreen({super.key});

  @override
  State<OrderPlannerScreen> createState() => _OrderPlannerScreenState();
}

class _OrderPlannerScreenState extends State<OrderPlannerScreen> {
  final _db = DatabaseHelper.instance;
  final _targetController = TextEditingController();
  final Set<int> _selectedIds = {};

  List<FoodItem> _menu = [];
  DateTime _date = DateUtils.dateOnly(DateTime.now());
  bool _loading = true;
  bool _saving = false;

  int? get _targetCents => parseCents(_targetController.text);

  List<FoodItem> get _selectedItems =>
      _menu.where((item) => _selectedIds.contains(item.id)).toList();

  int get _totalCents =>
      _selectedItems.fold(0, (sum, item) => sum + item.priceCents);

  @override
  void initState() {
    super.initState();
    _loadMenu();
  }

  @override
  void dispose() {
    _targetController.dispose();
    super.dispose();
  }

  Future<void> _loadMenu() async {
    final items = await _db.getFoodItems();
    if (!mounted) return;
    setState(() {
      _menu = items;
      _loading = false;
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    setState(() => _date = picked);
  }

  /// Selects or unselects an item. Blocks any pick that would go over the target.
  void _toggleItem(FoodItem item, bool selected) {
    if (!selected) {
      setState(() => _selectedIds.remove(item.id));
      return;
    }

    final target = _targetCents;
    if (target == null || target == 0) {
      _showMessage('Enter a target cost first.');
      return;
    }
    if (_totalCents + item.priceCents > target) {
      _showMessage('Adding ${item.name} would put you over your target.');
      return;
    }
    setState(() => _selectedIds.add(item.id!));
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  /// Validates the plan, asks before replacing another plan on the same date, then saves.
  Future<void> _save() async {
    final target = _targetCents;
    if (target == null || target == 0) {
      _showMessage('Enter a valid target cost.');
      return;
    }
    if (_selectedIds.isEmpty) {
      _showMessage('Pick at least one item.');
      return;
    }
    if (_totalCents > target) {
      _showMessage('Your total is over the target. Remove an item or raise the target.');
      return;
    }

    setState(() => _saving = true);
    try {
      final existing = await _db.getOrderPlanByDate(_date);
      if (!mounted) return;

      if (existing != null) {
        final replace = await showConfirmDialog(
          context,
          title: 'Replace plan?',
          message: 'You already have a plan for ${formatDisplayDate(_date)}. Replace it?',
          confirmLabel: 'Replace',
        );
        if (!replace) return;
      }

      await _db.saveOrderPlan(OrderPlan(
        date: _date,
        targetCents: target,
        items: _selectedItems,
      ));
      if (!mounted) return;

      _showMessage('Plan saved for ${formatDisplayDate(_date)}.');
      Navigator.of(context).pop(true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Plan an Order')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: _targetController,
                        keyboardType:
                            const TextInputType.numberWithOptions(decimal: true),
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
                        label: Text(formatDisplayDate(_date)),
                      ),
                    ],
                  ),
                ),
                _BudgetSummary(totalCents: _totalCents, targetCents: _targetCents),
                const Divider(height: 1),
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
            onPressed: _loading || _saving ? null : _save,
            icon: const Icon(Icons.save),
            label: const Text('Save Plan'),
          ),
        ),
      ),
    );
  }
}

class _BudgetSummary extends StatelessWidget {
  const _BudgetSummary({required this.totalCents, required this.targetCents});

  final int totalCents;
  final int? targetCents;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final remaining = (targetCents ?? 0) - totalCents;
    final isOver = remaining < 0;

    return Container(
      width: double.infinity,
      color: colorScheme.secondaryContainer,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Total: ${formatMoney(totalCents)}',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Text(
            isOver
                ? 'Over by ${formatMoney(-remaining)}'
                : 'Left: ${formatMoney(remaining)}',
            style: TextStyle(color: isOver ? colorScheme.error : null),
          ),
        ],
      ),
    );
  }
}
