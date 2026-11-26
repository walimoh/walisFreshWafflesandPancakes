import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Round golden logo with a berry red ring.
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 120});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.waffleGold,
        border: Border.all(color: AppColors.berryRed, width: size * 0.06),
      ),
      child: Icon(
        Icons.bakery_dining,
        size: size * 0.55,
        color: AppColors.syrupBrown,
      ),
    );
  }
}
