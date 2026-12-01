import 'package:material_ui/material_ui.dart';

import '../data/database_helper.dart';
import '../models/order_plan.dart';
import '../utils/formatters.dart';
import '../widgets/order_plan_card.dart';

/// Finds the plan for a date and lists every saved plan, newest first.
class OrderPlansScreen extends StatefulWidget {
  const OrderPlansScreen({super.key});

  @override
  State<OrderPlansScreen> createState() => _OrderPlansScreenState();
}

class _OrderPlansScreenState extends State<OrderPlansScreen> {
  List<OrderPlan> _plans = [];
  DateTime? _searchDate;
  OrderPlan? _searchResult;

  @override
  void initState() {
    super.initState();
    _loadPlans();
  }

  /// Reloads the list and re-runs the date search, if there is one.
  Future<void> _loadPlans() async {
    final plans = await DatabaseHelper.instance.getAllOrderPlans();
    OrderPlan? result;
    if (_searchDate != null) {
      result = await DatabaseHelper.instance.getOrderPlanByDate(_searchDate!);
    }
    setState(() {
      _plans = plans;
      _searchResult = result;
    });
  }

  Future<void> _searchByDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _searchDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;

    final plan = await DatabaseHelper.instance.getOrderPlanByDate(picked);
    setState(() {
      _searchDate = picked;
      _searchResult = plan;
    });
  }

  Widget _buildCard(OrderPlan plan) {
    return OrderPlanCard(plan: plan);
  }

  @override
  Widget build(BuildContext context) {
    final titleStyle = Theme.of(context).textTheme.titleMedium;

    return Scaffold(
      appBar: AppBar(title: const Text('Order Plans')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Find a plan by date', style: titleStyle),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _searchByDate,
            icon: const Icon(Icons.search),
            label: Text(_searchDate == null ? 'Pick a date' : formatDate(_searchDate!)),
          ),
          if (_searchDate != null)
            _searchResult == null
                ? Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text('No plan found for ${formatDate(_searchDate!)}.'),
                  )
                : _buildCard(_searchResult!),
          const SizedBox(height: 24),
          Text('All plans (newest first)', style: titleStyle),
          const SizedBox(height: 8),
          if (_plans.isEmpty) const Text('No order plans saved yet.'),
          for (final plan in _plans) _buildCard(plan),
        ],
      ),
    );
  }
}
