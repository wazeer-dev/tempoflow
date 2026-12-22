import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../models/task_models.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../utils/icon_catalog.dart';

Future<void> showTaskEditorSheet({
  required BuildContext context,
  required AppController controller,
  TaskItem? existingTask,
  DateTime? initialDueDate,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _TaskEditorSheet(
      controller: controller,
      existingTask: existingTask,
      initialDueDate: initialDueDate,
    ),
  );
}

class _TaskEditorSheet extends StatefulWidget {
  final AppController controller;
  final TaskItem? existingTask;
  final DateTime? initialDueDate;

  const _TaskEditorSheet({
    required this.controller,
    this.existingTask,
    this.initialDueDate,
  });

  @override
  State<_TaskEditorSheet> createState() => _TaskEditorSheetState();
}

class _TaskEditorSheetState extends State<_TaskEditorSheet> {
  final _titleController = TextEditingController();
  final _notesController = TextEditingController();
  final _subtaskController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  late String _categoryId;
  late TaskPriority _priority;
  DateTime? _dueDate;
  TimeOfDay? _dueTime;
  late int _estimatedMinutes;
  late RecurrenceType _recurrence;
  late List<SubTask> _subtasks;

  bool get _isEditing => widget.existingTask != null;

  @override
  void initState() {
    super.initState();
    final t = widget.existingTask;
    if (t != null) {
      _titleController.text = t.title;
      _notesController.text = t.notes;
      _categoryId = t.categoryId;
      _priority = t.priority;
      _dueDate = t.dueDate;
      _dueTime = (t.dueHour != null && t.dueMinute != null)
          ? TimeOfDay(hour: t.dueHour!, minute: t.dueMinute!)
          : null;
      _estimatedMinutes = t.estimatedMinutes;
      _recurrence = t.recurrence;
      _subtasks = List<SubTask>.from(t.subtasks);
    } else {
      _categoryId = widget.controller.categories.isNotEmpty
          ? widget.controller.categories.first.id
          : 'work';
      _priority = TaskPriority.medium;
      final now = DateTime.now();
      _dueDate = widget.initialDueDate ?? DateTime(now.year, now.month, now.day);
      _dueTime = null;
      _estimatedMinutes = 30;
      _recurrence = RecurrenceType.none;
      _subtasks = [];
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    _subtaskController.dispose();
    super.dispose();
  }

  void _addSubtask() {
    final text = _subtaskController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _subtasks.add(
        SubTask(
          id: 'st-${DateTime.now().microsecondsSinceEpoch}',
          title: text,
        ),
      );
      _subtaskController.clear();
    });
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) {
      setState(() => _dueDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _dueTime ?? const TimeOfDay(hour: 10, minute: 0),
    );
    if (picked != null) {
      setState(() {
        _dueDate ??= DateTime.now();
        _dueTime = picked;
      });
    }
  }

  bool _isSameDay(DateTime? a, DateTime b) {
    if (a == null) return false;
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final pendingSub = _subtaskController.text.trim();
    if (pendingSub.isNotEmpty) {
      _subtasks.add(
        SubTask(
          id: 'st-${DateTime.now().microsecondsSinceEpoch}',
          title: pendingSub,
        ),
      );
    }

    if (_isEditing) {
      final t = widget.existingTask!;
      await widget.controller.updateTask(
        t.copyWith(
          title: _titleController.text.trim(),
          notes: _notesController.text.trim(),
          categoryId: _categoryId,
          priority: _priority,
          dueDate: _dueDate,
          clearDueDate: _dueDate == null,
          dueHour: _dueTime?.hour,
          dueMinute: _dueTime?.minute,
          clearDueTime: _dueTime == null,
          estimatedMinutes: _estimatedMinutes,
          recurrence: _recurrence,
          subtasks: _subtasks,
        ),
      );
    } else {
      await widget.controller.addTask(
        title: _titleController.text.trim(),
        notes: _notesController.text.trim(),
        categoryId: _categoryId,
        priority: _priority,
        dueDate: _dueDate,
        dueHour: _dueTime?.hour,
        dueMinute: _dueTime?.minute,
        estimatedMinutes: _estimatedMinutes,
        recurrence: _recurrence,
        subtasks: _subtasks,
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final nextWeek = today.add(const Duration(days: 7));
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      margin: EdgeInsets.only(top: 24, bottom: bottomInset),
      decoration: BoxDecoration(
        color: palette.surfaceCard,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          Container(
            width: 42,
            height: 4,
            decoration: BoxDecoration(
              color: palette.borderSubtle,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 12, 8),
            child: Row(
              children: [
                Text(
                  _isEditing ? 'Edit Task' : 'New Task',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: palette.textPrimary,
                  ),
                ),
                const Spacer(),
                if (_isEditing) ...[
                  IconButton(
                    tooltip: 'Start focus timer',
                    onPressed: () {
                      Navigator.of(context).pop();
                      widget.controller.startTimerForTask(widget.existingTask!);
                    },
                    icon: Icon(Icons.play_circle_fill_rounded,
                        color: palette.emerald),
                  ),
                  IconButton(
                    tooltip: 'Duplicate task',
                    onPressed: () async {
                      await widget.controller
                          .duplicateTask(widget.existingTask!);
                      if (context.mounted) Navigator.of(context).pop();
                    },
                    icon: Icon(Icons.copy_rounded,
                        size: 20, color: palette.textSecondary),
                  ),
                  IconButton(
                    tooltip: 'Delete task',
                    onPressed: () async {
                      final removed = await widget.controller
                          .deleteTask(widget.existingTask!.id);
                      if (context.mounted) {
                        Navigator.of(context).pop();
                        if (removed != null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Deleted "${removed.title}"'),
                              action: SnackBarAction(
                                label: 'Undo',
                                onPressed: () =>
                                    widget.controller.restoreTask(removed),
                              ),
                            ),
                          );
                        }
                      }
                    },
                    icon: Icon(Icons.delete_outline_rounded,
                        color: palette.danger),
                  ),
                ],
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(Icons.close_rounded, color: palette.textSecondary),
                ),
              ],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: _titleController,
                      autofocus: !_isEditing,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Task title',
                        hintText: 'e.g. Finish project proposal',
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Please enter a task title'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _notesController,
                      maxLines: 2,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Notes (optional)',
                        hintText: 'Add details, links, or checklist context...',
                      ),
                    ),
                    const SizedBox(height: 18),
                    _sectionLabel(context, 'Priority'),
                    const SizedBox(height: 8),
                    Row(
                      children: TaskPriority.values.map((p) {
                        final selected = _priority == p;
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: p != TaskPriority.low ? 8 : 0,
                            ),
                            child: InkWell(
                              onTap: () => setState(() => _priority = p),
                              borderRadius: BorderRadius.circular(12),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                  horizontal: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? p.color.withValues(alpha: 0.14)
                                      : palette.surfaceSubtle,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: selected
                                        ? p.color
                                        : palette.borderSubtle,
                                    width: selected ? 1.5 : 1,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(p.icon, size: 15, color: p.color),
                                    const SizedBox(width: 3),
                                    Flexible(
                                      child: Text(
                                        p.label,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: selected
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                          color: selected
                                              ? p.color
                                              : palette.textSecondary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    _sectionLabel(context, 'Category'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: widget.controller.categories.map((cat) {
                        final selected = _categoryId == cat.id;
                        return ChoiceChip(
                          selected: selected,
                          showCheckmark: false,
                          avatar: Icon(
                            IconCatalog.getIcon(cat.iconKey),
                            size: 16,
                            color: selected ? Colors.white : cat.color,
                          ),
                          label: Text(cat.name),
                          labelStyle: TextStyle(
                            color: selected
                                ? Colors.white
                                : palette.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                          selectedColor: cat.color,
                          backgroundColor: palette.surfaceSubtle,
                          side: BorderSide(
                            color: selected ? cat.color : palette.borderSubtle,
                          ),
                          onSelected: (_) =>
                              setState(() => _categoryId = cat.id),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    _sectionLabel(context, 'Schedule'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _quickChip(
                          context,
                          label: 'Today',
                          selected: _isSameDay(_dueDate, today),
                          onTap: () => setState(() => _dueDate = today),
                        ),
                        _quickChip(
                          context,
                          label: 'Tomorrow',
                          selected: _isSameDay(_dueDate, tomorrow),
                          onTap: () => setState(() => _dueDate = tomorrow),
                        ),
                        _quickChip(
                          context,
                          label: 'Next Week',
                          selected: _isSameDay(_dueDate, nextWeek),
                          onTap: () => setState(() => _dueDate = nextWeek),
                        ),
                        ActionChip(
                          avatar: Icon(
                            Icons.calendar_month_rounded,
                            size: 16,
                            color: palette.indigo,
                          ),
                          label: Text(
                            _dueDate != null
                                ? DateFormat('EEE, MMM d').format(_dueDate!)
                                : 'Pick date',
                          ),
                          onPressed: _pickDate,
                        ),
                        ActionChip(
                          avatar: Icon(
                            Icons.access_time_rounded,
                            size: 16,
                            color: palette.emerald,
                          ),
                          label: Text(
                            _dueTime != null
                                ? _dueTime!.format(context)
                                : 'Add time',
                          ),
                          onPressed: _pickTime,
                        ),
                        if (_dueDate != null)
                          ActionChip(
                            label: const Text('Clear date'),
                            onPressed: () => setState(() {
                              _dueDate = null;
                              _dueTime = null;
                            }),
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _sectionLabel(context, 'Estimated Duration'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [15, 30, 45, 60, 90, 120].map((mins) {
                        final selected = _estimatedMinutes == mins;
                        final label =
                            mins >= 60 ? '${mins ~/ 60}h${mins % 60 == 0 ? '' : ' ${mins % 60}m'}' : '${mins}m';
                        return _quickChip(
                          context,
                          label: label,
                          selected: selected,
                          onTap: () => setState(() => _estimatedMinutes = mins),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    _sectionLabel(context, 'Repeat'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: RecurrenceType.values.map((r) {
                        return _quickChip(
                          context,
                          label: r.label,
                          selected: _recurrence == r,
                          onTap: () => setState(() => _recurrence = r),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    _sectionLabel(context, 'Subtasks (${_subtasks.length})'),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _subtaskController,
                            textCapitalization: TextCapitalization.sentences,
                            onSubmitted: (_) => _addSubtask(),
                            decoration: const InputDecoration(
                              hintText: 'Add a step or checklist item...',
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton.tonal(
                          onPressed: _addSubtask,
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 13,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Icon(Icons.add_rounded),
                        ),
                      ],
                    ),
                    if (_subtasks.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      ...List.generate(_subtasks.length, (idx) {
                        final st = _subtasks[idx];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Material(
                            color: palette.surfaceSubtle,
                            borderRadius: BorderRadius.circular(12),
                            clipBehavior: Clip.antiAlias,
                            child: ListTile(
                              dense: true,
                              contentPadding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                              leading: Checkbox(
                                value: st.isCompleted,
                                activeColor: palette.emerald,
                                onChanged: (val) => setState(() {
                                  _subtasks[idx] =
                                      st.copyWith(isCompleted: val ?? false);
                                }),
                              ),
                              title: Text(
                                st.title,
                                style: TextStyle(
                                  decoration: st.isCompleted
                                      ? TextDecoration.lineThrough
                                      : TextDecoration.none,
                                ),
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.close_rounded, size: 18),
                                onPressed: () =>
                                    setState(() => _subtasks.removeAt(idx)),
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton.icon(
                        onPressed: _save,
                        style: FilledButton.styleFrom(
                          backgroundColor: palette.indigo,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        icon: Icon(
                          _isEditing ? Icons.save_rounded : Icons.add_task_rounded,
                        ),
                        label: Text(
                          _isEditing ? 'Save Changes' : 'Create Task',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(BuildContext context, String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: context.palette.textSecondary,
        letterSpacing: 0.2,
      ),
    );
  }

  Widget _quickChip(
    BuildContext context, {
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final palette = context.palette;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      labelStyle: TextStyle(
        color: selected ? palette.indigo : palette.textPrimary,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      ),
      selectedColor: palette.indigoContainer,
      backgroundColor: palette.surfaceSubtle,
      side: BorderSide(
        color: selected ? palette.indigo : palette.borderSubtle,
      ),
      onSelected: (_) => onTap(),
    );
  }
}
