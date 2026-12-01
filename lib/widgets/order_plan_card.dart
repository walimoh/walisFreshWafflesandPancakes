import 'package:material_ui/material_ui.dart';

import '../models/order_plan.dart';
import '../utils/formatters.dart';

/// Card showing a plan's date, total and items.
class OrderPlanCard extends StatelessWidget {
  const OrderPlanCard({super.key, required this.plan, this.onTap, this.onLongPress});

  final OrderPlan plan;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                formatDate(plan.date),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text('Total ${formatMoney(plan.totalCents)} of ${formatMoney(plan.targetCents)}'),
              const SizedBox(height: 8),
              for (final item in plan.items)
                Text('- ${item.name}  ${formatMoney(item.priceCents)}'),
            ],
          ),
        ),
      ),
    );
  }
}
