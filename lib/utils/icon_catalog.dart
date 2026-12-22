import 'package:material_ui/material_ui.dart';

class IconCatalog {
  static const Map<String, IconData> icons = {
    'work': Icons.work_outline_rounded,
    'study': Icons.school_outlined,
    'freelance': Icons.laptop_mac_rounded,
    'meetings': Icons.groups_outlined,
    'personal': Icons.person_outline_rounded,
    'finance': Icons.account_balance_wallet_outlined,
    'health': Icons.fitness_center_rounded,
    'shopping': Icons.shopping_bag_outlined,
    'creative': Icons.palette_outlined,
    'home': Icons.home_outlined,
    'bolt': Icons.bolt_rounded,
    'bookmark': Icons.bookmark_outline_rounded,
  };

  static const List<String> keys = [
    'work',
    'study',
    'freelance',
    'meetings',
    'personal',
    'finance',
    'health',
    'shopping',
    'creative',
    'home',
    'bolt',
    'bookmark',
  ];

  static IconData getIcon(String key) {
    return icons[key] ?? Icons.label_outline_rounded;
  }

  static const List<int> categoryColors = [
    0xFF4F46E5, // Indigo
    0xFF059669, // Emerald
    0xFF0284C7, // Sky
    0xFF7C3AED, // Violet
    0xFFD97706, // Amber
    0xFFE11D48, // Rose
    0xFF0D9488, // Teal
    0xFF475569, // Slate
  ];
}
