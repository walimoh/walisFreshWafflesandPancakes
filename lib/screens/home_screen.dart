import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/brand_logo.dart';
import 'menu_screen.dart';
import 'order_planner_screen.dart';
import 'order_plans_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text("Wali's Waffles & Pancakes")),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const BrandLogo(),
                const SizedBox(height: 16),
                Text(
                  "Wali's Waffles & Pancakes",
                  textAlign: TextAlign.center,
                  style: textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.syrupBrown,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Fresh off the iron and the griddle.',
                  style: textTheme.bodyMedium,
                ),
                const SizedBox(height: 32),
                _HomeButton(
                  icon: Icons.restaurant_menu,
                  label: 'Menu',
                  onPressed: () => _open(context, const MenuScreen()),
                ),
                _HomeButton(
                  icon: Icons.add_shopping_cart,
                  label: 'Plan an Order',
                  onPressed: () => _open(context, const OrderPlannerScreen()),
                ),
                _HomeButton(
                  icon: Icons.history,
                  label: 'Order Plans',
                  onPressed: () => _open(context, const OrderPlansScreen()),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeButton extends StatelessWidget {
  const _HomeButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: onPressed,
          icon: Icon(icon),
          label: Text(label),
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
      ),
    );
  }
}
