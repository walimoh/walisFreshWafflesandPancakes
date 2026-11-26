import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const WalisWafflesApp());
}

class WalisWafflesApp extends StatelessWidget {
  const WalisWafflesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Wali's Waffles & Pancakes",
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const HomeScreen(),
    );
  }
}
