import 'package:material_ui/material_ui.dart';

enum TaskPriority {
  high,
  medium,
  low;

  String get label {
    switch (this) {
      case TaskPriority.high:
        return 'High';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.low:
        return 'Low';
    }
  }

  int get sortWeight {
    switch (this) {
      case TaskPriority.high:
        return 0;
      case TaskPriority.medium:
        return 1;
      case TaskPriority.low:
        return 2;
    }
  }

  Color get color {
    switch (this) {
      case TaskPriority.high:
        return const Color(0xFFDC2626);
      case TaskPriority.medium:
        return const Color(0xFFD97706);
      case TaskPriority.low:
        return const Color(0xFF0284C7);
    }
  }

  IconData get icon {
    switch (this) {
      case TaskPriority.high:
        return Icons.keyboard_double_arrow_up_rounded;
      case TaskPriority.medium:
        return Icons.remove_rounded;
      case TaskPriority.low:
        return Icons.keyboard_arrow_down_rounded;
    }
  }

  static TaskPriority fromName(String? value) {
    return TaskPriority.values.firstWhere(
      (e) => e.name == value,
      orElse: () => TaskPriority.medium,
    );
  }
}

enum RecurrenceType {
  none,
  daily,
  weekdays,
  weekly;

  String get label {
    switch (this) {
      case RecurrenceType.none:
        return 'None';
      case RecurrenceType.daily:
        return 'Daily';
      case RecurrenceType.weekdays:
        return 'Weekdays';
      case RecurrenceType.weekly:
        return 'Weekly';
    }
  }

  static RecurrenceType fromName(String? value) {
    return RecurrenceType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => RecurrenceType.none,
    );
  }
}

enum TaskFilter {
  all,
  today,
  upcoming,
  overdue,
  completed;

  String get label {
    switch (this) {
      case TaskFilter.all:
        return 'All';
      case TaskFilter.today:
        return 'Today';
      case TaskFilter.upcoming:
        return 'Upcoming';
      case TaskFilter.overdue:
        return 'Overdue';
      case TaskFilter.completed:
        return 'Done';
    }
  }
}

enum TaskSort {
  smart,
  priority,
  newest,
  duration;

  String get label {
    switch (this) {
      case TaskSort.smart:
        return 'Due Date';
      case TaskSort.priority:
        return 'Priority';
      case TaskSort.newest:
        return 'Newest';
      case TaskSort.duration:
        return 'Duration';
    }
  }
}

class TaskCategory {
  final String id;
  final String name;
  final int colorValue;
  final String iconKey;
  final bool isCustom;

  const TaskCategory({
    required this.id,
    required this.name,
    required this.colorValue,
    required this.iconKey,
    this.isCustom = false,
  });

  Color get color => Color(colorValue);

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'colorValue': colorValue,
        'iconKey': iconKey,
        'isCustom': isCustom,
      };

  factory TaskCategory.fromJson(Map<String, dynamic> json) => TaskCategory(
        id: json['id'] as String,
        name: json['name'] as String,
        colorValue: (json['colorValue'] as num).toInt(),
        iconKey: (json['iconKey'] as String?) ?? 'bookmark',
        isCustom: (json['isCustom'] as bool?) ?? false,
      );

  static const List<TaskCategory> defaults = [
    TaskCategory(
      id: 'work',
      name: 'Work',
      colorValue: 0xFF4F46E5,
      iconKey: 'work',
    ),
    TaskCategory(
      id: 'study',
      name: 'Study',
      colorValue: 0xFF0284C7,
      iconKey: 'study',
    ),
    TaskCategory(
      id: 'freelance',
      name: 'Freelance',
      colorValue: 0xFF059669,
      iconKey: 'freelance',
    ),
    TaskCategory(
      id: 'meetings',
      name: 'Meetings',
      colorValue: 0xFF7C3AED,
      iconKey: 'meetings',
    ),
    TaskCategory(
      id: 'personal',
      name: 'Personal',
      colorValue: 0xFFD97706,
      iconKey: 'personal',
    ),
  ];
}

class SubTask {
  final String id;
  final String title;
  final bool isCompleted;

  const SubTask({
    required this.id,
    required this.title,
    this.isCompleted = false,
  });

  SubTask copyWith({
    String? id,
    String? title,
    bool? isCompleted,
  }) =>
      SubTask(
        id: id ?? this.id,
        title: title ?? this.title,
        isCompleted: isCompleted ?? this.isCompleted,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'isCompleted': isCompleted,
      };

  factory SubTask.fromJson(Map<String, dynamic> json) => SubTask(
        id: json['id'] as String,
        title: json['title'] as String,
        isCompleted: (json['isCompleted'] as bool?) ?? false,
      );
}

class TaskItem {
  final String id;
  final String title;
  final String notes;
  final String categoryId;
  final TaskPriority priority;
  final DateTime? dueDate;
  final int? dueHour;
  final int? dueMinute;
  final int estimatedMinutes;
  final int trackedMinutes;
  final bool isCompleted;
  final DateTime? completedAt;
  final DateTime createdAt;
  final RecurrenceType recurrence;
  final List<SubTask> subtasks;
  final bool isSample;

  const TaskItem({
    required this.id,
    required this.title,
    this.notes = '',
    required this.categoryId,
    this.priority = TaskPriority.medium,
    this.dueDate,
    this.dueHour,
    this.dueMinute,
    this.estimatedMinutes = 30,
    this.trackedMinutes = 0,
    this.isCompleted = false,
    this.completedAt,
    required this.createdAt,
    this.recurrence = RecurrenceType.none,
    this.subtasks = const [],
    this.isSample = false,
  });

  bool get hasDueTime => dueDate != null && dueHour != null && dueMinute != null;

  DateTime? get dueDateTime {
    if (dueDate == null) return null;
    if (dueHour != null && dueMinute != null) {
      return DateTime(
        dueDate!.year,
        dueDate!.month,
        dueDate!.day,
        dueHour!,
        dueMinute!,
      );
    }
    return DateTime(dueDate!.year, dueDate!.month, dueDate!.day, 23, 59);
  }

  bool get isDueToday {
    if (dueDate == null) return false;
    final now = DateTime.now();
    return dueDate!.year == now.year &&
        dueDate!.month == now.month &&
        dueDate!.day == now.day;
  }

  bool get isOverdue {
    if (isCompleted || dueDate == null) return false;
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final dueDayStart = DateTime(dueDate!.year, dueDate!.month, dueDate!.day);
    if (dueDayStart.isBefore(todayStart)) return true;
    if (hasDueTime && dueDayStart.isAtSameMomentAs(todayStart)) {
      return dueDateTime!.isBefore(now);
    }
    return false;
  }

  bool get isUpcoming {
    if (isCompleted || dueDate == null) return false;
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final dueDayStart = DateTime(dueDate!.year, dueDate!.month, dueDate!.day);
    return dueDayStart.isAfter(todayStart);
  }

  int get completedSubtasks => subtasks.where((s) => s.isCompleted).length;

  double get subtaskProgress =>
      subtasks.isEmpty ? 0.0 : completedSubtasks / subtasks.length;

  TaskItem copyWith({
    String? id,
    String? title,
    String? notes,
    String? categoryId,
    TaskPriority? priority,
    DateTime? dueDate,
    bool clearDueDate = false,
    int? dueHour,
    int? dueMinute,
    bool clearDueTime = false,
    int? estimatedMinutes,
    int? trackedMinutes,
    bool? isCompleted,
    DateTime? completedAt,
    bool clearCompletedAt = false,
    DateTime? createdAt,
    RecurrenceType? recurrence,
    List<SubTask>? subtasks,
    bool? isSample,
  }) {
    return TaskItem(
      id: id ?? this.id,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      categoryId: categoryId ?? this.categoryId,
      priority: priority ?? this.priority,
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      dueHour:
          (clearDueDate || clearDueTime) ? null : (dueHour ?? this.dueHour),
      dueMinute:
          (clearDueDate || clearDueTime) ? null : (dueMinute ?? this.dueMinute),
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      trackedMinutes: trackedMinutes ?? this.trackedMinutes,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: clearCompletedAt ? null : (completedAt ?? this.completedAt),
      createdAt: createdAt ?? this.createdAt,
      recurrence: recurrence ?? this.recurrence,
      subtasks: subtasks ?? this.subtasks,
      isSample: isSample ?? this.isSample,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'notes': notes,
        'categoryId': categoryId,
        'priority': priority.name,
        'dueDate': dueDate?.toIso8601String(),
        'dueHour': dueHour,
        'dueMinute': dueMinute,
        'estimatedMinutes': estimatedMinutes,
        'trackedMinutes': trackedMinutes,
        'isCompleted': isCompleted,
        'completedAt': completedAt?.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
        'recurrence': recurrence.name,
        'subtasks': subtasks.map((s) => s.toJson()).toList(),
        'isSample': isSample,
      };

  factory TaskItem.fromJson(Map<String, dynamic> json) => TaskItem(
        id: json['id'] as String,
        title: json['title'] as String,
        notes: (json['notes'] as String?) ?? '',
        categoryId: (json['categoryId'] as String?) ?? 'work',
        priority: TaskPriority.fromName(json['priority'] as String?),
        dueDate: json['dueDate'] != null
            ? DateTime.tryParse(json['dueDate'] as String)
            : null,
        dueHour: (json['dueHour'] as num?)?.toInt(),
        dueMinute: (json['dueMinute'] as num?)?.toInt(),
        estimatedMinutes: (json['estimatedMinutes'] as num?)?.toInt() ?? 30,
        trackedMinutes: (json['trackedMinutes'] as num?)?.toInt() ?? 0,
        isCompleted: (json['isCompleted'] as bool?) ?? false,
        completedAt: json['completedAt'] != null
            ? DateTime.tryParse(json['completedAt'] as String)
            : null,
        createdAt: json['createdAt'] != null
            ? (DateTime.tryParse(json['createdAt'] as String) ?? DateTime.now())
            : DateTime.now(),
        recurrence: RecurrenceType.fromName(json['recurrence'] as String?),
        subtasks: (json['subtasks'] as List<dynamic>?)
                ?.map((e) => SubTask.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
        isSample: (json['isSample'] as bool?) ?? false,
      );
}

class FocusSession {
  final String id;
  final String? taskId;
  final String taskTitle;
  final String categoryId;
  final int durationMinutes;
  final DateTime completedAt;
  final bool isBreak;

  const FocusSession({
    required this.id,
    this.taskId,
    required this.taskTitle,
    required this.categoryId,
    required this.durationMinutes,
    required this.completedAt,
    this.isBreak = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'taskId': taskId,
        'taskTitle': taskTitle,
        'categoryId': categoryId,
        'durationMinutes': durationMinutes,
        'completedAt': completedAt.toIso8601String(),
        'isBreak': isBreak,
      };

  factory FocusSession.fromJson(Map<String, dynamic> json) => FocusSession(
        id: json['id'] as String,
        taskId: json['taskId'] as String?,
        taskTitle: (json['taskTitle'] as String?) ?? 'Focus Session',
        categoryId: (json['categoryId'] as String?) ?? 'work',
        durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 25,
        completedAt: json['completedAt'] != null
            ? (DateTime.tryParse(json['completedAt'] as String) ??
                DateTime.now())
            : DateTime.now(),
        isBreak: (json['isBreak'] as bool?) ?? false,
      );
}

class AppSettings {
  final ThemeMode themeMode;
  final int defaultFocusMinutes;
  final int shortBreakMinutes;
  final int dailyTaskGoal;
  final String userName;
  final bool showCompletedOnHome;

  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.defaultFocusMinutes = 25,
    this.shortBreakMinutes = 5,
    this.dailyTaskGoal = 5,
    this.userName = '',
    this.showCompletedOnHome = true,
  });

  AppSettings copyWith({
    ThemeMode? themeMode,
    int? defaultFocusMinutes,
    int? shortBreakMinutes,
    int? dailyTaskGoal,
    String? userName,
    bool? showCompletedOnHome,
  }) =>
      AppSettings(
        themeMode: themeMode ?? this.themeMode,
        defaultFocusMinutes: defaultFocusMinutes ?? this.defaultFocusMinutes,
        shortBreakMinutes: shortBreakMinutes ?? this.shortBreakMinutes,
        dailyTaskGoal: dailyTaskGoal ?? this.dailyTaskGoal,
        userName: userName ?? this.userName,
        showCompletedOnHome: showCompletedOnHome ?? this.showCompletedOnHome,
      );

  Map<String, dynamic> toJson() => {
        'themeMode': themeMode.name,
        'defaultFocusMinutes': defaultFocusMinutes,
        'shortBreakMinutes': shortBreakMinutes,
        'dailyTaskGoal': dailyTaskGoal,
        'userName': userName,
        'showCompletedOnHome': showCompletedOnHome,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final modeStr = json['themeMode'] as String?;
    final themeMode = ThemeMode.values.firstWhere(
      (m) => m.name == modeStr,
      orElse: () => ThemeMode.system,
    );
    return AppSettings(
      themeMode: themeMode,
      defaultFocusMinutes:
          ((json['defaultFocusMinutes'] as num?)?.toInt() ?? 25).clamp(5, 120),
      shortBreakMinutes:
          ((json['shortBreakMinutes'] as num?)?.toInt() ?? 5).clamp(1, 30),
      dailyTaskGoal:
          ((json['dailyTaskGoal'] as num?)?.toInt() ?? 5).clamp(1, 25),
      userName: (json['userName'] as String?) ?? '',
      showCompletedOnHome: (json['showCompletedOnHome'] as bool?) ?? true,
    );
  }
}
