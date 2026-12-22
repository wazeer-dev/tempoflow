import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../utils/icon_catalog.dart';

class SettingsScreen extends StatelessWidget {
  final AppController controller;

  const SettingsScreen({super.key, required this.controller});

  void _showAddCategoryDialog(BuildContext context) {
    final nameController = TextEditingController();
    int selectedColor = IconCatalog.categoryColors.first;
    String selectedIcon = IconCatalog.keys.first;

    showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setState) {
            return AlertDialog(
              title: const Text('New Category'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: nameController,
                      autofocus: true,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Category name',
                        hintText: 'e.g. Fitness, Clients, Errands',
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Color',
                      style:
                          TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: IconCatalog.categoryColors.map((hex) {
                        final selected = selectedColor == hex;
                        return GestureDetector(
                          onTap: () => setState(() => selectedColor = hex),
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: Color(hex),
                              shape: BoxShape.circle,
                              border: selected
                                  ? Border.all(
                                      color: ctx.palette.textPrimary,
                                      width: 2.5,
                                    )
                                  : null,
                            ),
                            child: selected
                                ? const Icon(Icons.check_rounded,
                                    size: 16, color: Colors.white)
                                : null,
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Icon',
                      style:
                          TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: IconCatalog.keys.map((key) {
                        final selected = selectedIcon == key;
                        return InkWell(
                          onTap: () => setState(() => selectedIcon = key),
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: selected
                                  ? Color(selectedColor).withValues(alpha: 0.18)
                                  : ctx.palette.surfaceSubtle,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: selected
                                    ? Color(selectedColor)
                                    : ctx.palette.borderSubtle,
                              ),
                            ),
                            child: Icon(
                              IconCatalog.getIcon(key),
                              size: 20,
                              color: selected
                                  ? Color(selectedColor)
                                  : ctx.palette.textSecondary,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () async {
                    final name = nameController.text.trim();
                    if (name.isEmpty) return;
                    await controller.addCategory(
                      name: name,
                      colorValue: selectedColor,
                      iconKey: selectedIcon,
                    );
                    if (ctx.mounted) Navigator.of(ctx).pop();
                  },
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showNameDialog(BuildContext context) {
    final ctrl = TextEditingController(text: controller.settings.userName);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Display Name'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Your name',
            hintText: 'Used in daily greetings',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              await controller.updateSettings(
                controller.settings.copyWith(userName: ctrl.text.trim()),
              );
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showExportDialog(BuildContext context) {
    final jsonText = controller.exportJson();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Export Backup (JSON)'),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: SelectableText(
              jsonText,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 11.5),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
          FilledButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: jsonText));
              if (ctx.mounted) {
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Backup JSON copied to clipboard!')),
                );
              }
            },
            icon: const Icon(Icons.copy_rounded, size: 16),
            label: const Text('Copy All'),
          ),
        ],
      ),
    );
  }

  void _showImportDialog(BuildContext context) {
    final ctrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Import Backup (JSON)'),
        content: TextField(
          controller: ctrl,
          maxLines: 7,
          decoration: const InputDecoration(
            hintText: 'Paste exported TempoFlow JSON here...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              try {
                final count = await controller.importJson(ctrl.text.trim());
                if (ctx.mounted) {
                  Navigator.of(ctx).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Imported $count tasks!')),
                  );
                }
              } catch (e) {
                if (ctx.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Import failed: $e')),
                  );
                }
              }
            },
            child: const Text('Import'),
          ),
        ],
      ),
    );
  }

  void _confirmReset(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset All Data?'),
        content: const Text(
          'This will permanently remove all tasks, focus history, and custom categories from this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: ctx.palette.danger,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              await controller.resetAllData();
              if (ctx.mounted) {
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('All local data cleared.')),
                );
              }
            },
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final palette = context.palette;
    final settings = c.settings;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Settings',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w800,
                color: palette.textPrimary,
              ),
            ),
            Text(
              'Appearance, categories & local data',
              style: TextStyle(
                fontSize: 12.5,
                color: palette.textSecondary,
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 36),
        children: [
          // Appearance
          _sectionCard(
            context,
            title: 'Appearance',
            icon: Icons.palette_outlined,
            children: [
              Text(
                'Theme Mode',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: palette.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<ThemeMode>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(
                      value: ThemeMode.system,
                      icon: Icon(Icons.brightness_auto_rounded, size: 16),
                      label: Text('System'),
                    ),
                    ButtonSegment(
                      value: ThemeMode.light,
                      icon: Icon(Icons.light_mode_rounded, size: 16),
                      label: Text('Light'),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      icon: Icon(Icons.dark_mode_rounded, size: 16),
                      label: Text('Dark'),
                    ),
                  ],
                  selected: {settings.themeMode},
                  onSelectionChanged: (selection) => c.updateSettings(
                    settings.copyWith(themeMode: selection.first),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Show completed tasks in All view',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                value: settings.showCompletedOnHome,
                activeThumbColor: palette.emerald,
                onChanged: (v) => c.updateSettings(
                  settings.copyWith(showCompletedOnHome: v),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Productivity preferences
          _sectionCard(
            context,
            title: 'Preferences',
            icon: Icons.tune_rounded,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Display Name',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  settings.userName.isEmpty
                      ? 'Not set (tap to personalize greeting)'
                      : settings.userName,
                ),
                trailing: const Icon(Icons.edit_outlined, size: 19),
                onTap: () => _showNameDialog(context),
              ),
              const Divider(height: 16),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Daily Task Goal',
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${settings.dailyTaskGoal} tasks',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: palette.indigo,
                    ),
                  ),
                ],
              ),
              Slider(
                value: settings.dailyTaskGoal.toDouble(),
                min: 1,
                max: 15,
                divisions: 14,
                activeColor: palette.indigo,
                onChanged: (val) => c.updateSettings(
                  settings.copyWith(dailyTaskGoal: val.round()),
                ),
              ),
              const Divider(height: 12),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Default Focus Session',
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(width: 8),
                  DropdownButton<int>(
                    value: settings.defaultFocusMinutes,
                    underline: const SizedBox.shrink(),
                    items: [15, 20, 25, 30, 45, 60].map((m) {
                      return DropdownMenuItem(value: m, child: Text('$m min'));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        c.updateSettings(
                          settings.copyWith(defaultFocusMinutes: val),
                        );
                      }
                    },
                  ),
                ],
              ),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Short Break Duration',
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(width: 8),
                  DropdownButton<int>(
                    value: settings.shortBreakMinutes,
                    underline: const SizedBox.shrink(),
                    items: [3, 5, 10, 15].map((m) {
                      return DropdownMenuItem(value: m, child: Text('$m min'));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        c.updateSettings(
                          settings.copyWith(shortBreakMinutes: val),
                        );
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Categories
          _sectionCard(
            context,
            title: 'Categories',
            icon: Icons.label_outline_rounded,
            trailing: TextButton.icon(
              onPressed: () => _showAddCategoryDialog(context),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add'),
            ),
            children: [
              ...c.categories.map((cat) {
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: cat.color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      IconCatalog.getIcon(cat.iconKey),
                      size: 18,
                      color: cat.color,
                    ),
                  ),
                  title: Text(
                    cat.name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    cat.isCustom ? 'Custom category' : 'Default category',
                    style: TextStyle(
                      fontSize: 12,
                      color: palette.textSecondary,
                    ),
                  ),
                  trailing: c.categories.length > 1 && cat.isCustom
                      ? IconButton(
                          icon: Icon(Icons.delete_outline_rounded,
                              size: 20, color: palette.danger),
                          onPressed: () => c.deleteCategory(cat.id),
                        )
                      : null,
                );
              }),
            ],
          ),
          const SizedBox(height: 14),

          // Data & Backup
          _sectionCard(
            context,
            title: 'Data & Backup',
            icon: Icons.storage_rounded,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.download_rounded, color: palette.indigo),
                title: const Text('Export Backup (JSON)'),
                subtitle: const Text('Copy all tasks & sessions to clipboard'),
                onTap: () => _showExportDialog(context),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.upload_rounded, color: palette.emerald),
                title: const Text('Import Backup (JSON)'),
                subtitle: const Text('Restore tasks from an exported backup'),
                onTap: () => _showImportDialog(context),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading:
                    Icon(Icons.auto_awesome_rounded, color: palette.indigo),
                title: const Text('Load Sample Tasks'),
                subtitle: const Text('Add starter examples across categories'),
                onTap: () async {
                  await c.restoreSampleData();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Sample tasks loaded.')),
                    );
                  }
                },
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading:
                    Icon(Icons.cleaning_services_rounded, color: palette.warning),
                title: const Text('Clear Completed Tasks'),
                subtitle: Text('${c.completedCount} completed tasks'),
                onTap: () async {
                  await c.clearCompletedTasks();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Completed tasks cleared.')),
                    );
                  }
                },
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.delete_forever_rounded,
                    color: palette.danger),
                title: Text(
                  'Reset All Data',
                  style: TextStyle(
                    color: palette.danger,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: const Text('Delete everything stored on device'),
                onTap: () => _confirmReset(context),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // About
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: palette.surfaceCard,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: palette.borderSubtle),
            ),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF4F46E5), Color(0xFF059669)],
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.check_circle_rounded,
                    color: Colors.white,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'TempoFlow v1.0.0',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: palette.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Offline-first work & time manager. All data stays privately on your device.',
                        style: TextStyle(
                          fontSize: 12,
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    Widget? trailing,
    required List<Widget> children,
  }) {
    final palette = context.palette;
    return Material(
      color: palette.surfaceCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: palette.borderSubtle),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 19, color: palette.indigo),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: palette.textPrimary,
                  ),
                ),
                const Spacer(),
                ?trailing,
              ],
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}
