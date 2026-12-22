import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task_models.dart';

class StorageSnapshot {
  final List<TaskItem> tasks;
  final List<TaskCategory> categories;
  final List<FocusSession> sessions;
  final AppSettings settings;

  const StorageSnapshot({
    required this.tasks,
    required this.categories,
    required this.sessions,
    required this.settings,
  });
}

class StorageService {
  static const _tasksKey = 'tempoflow_tasks_v1';
  static const _categoriesKey = 'tempoflow_categories_v1';
  static const _sessionsKey = 'tempoflow_sessions_v1';
  static const _settingsKey = 'tempoflow_settings_v1';
  static const _seededKey = 'tempoflow_seeded_v1';

  Future<StorageSnapshot> load() async {
    final prefs = await SharedPreferences.getInstance();
    final isSeeded = prefs.getBool(_seededKey) ?? false;

    if (!isSeeded) {
      final sampleTasks = createSampleTasks();
      final sampleSessions = createSampleSessions();
      const defaultCategories = TaskCategory.defaults;
      const defaultSettings = AppSettings();
      await saveTasks(sampleTasks);
      await saveCategories(defaultCategories);
      await saveSessions(sampleSessions);
      await saveSettings(defaultSettings);
      await prefs.setBool(_seededKey, true);
      return StorageSnapshot(
        tasks: sampleTasks,
        categories: List<TaskCategory>.from(defaultCategories),
        sessions: sampleSessions,
        settings: defaultSettings,
      );
    }

    final tasks = _decodeList(
      prefs.getString(_tasksKey),
      (map) => TaskItem.fromJson(map),
    );
    final categories = _decodeList(
      prefs.getString(_categoriesKey),
      (map) => TaskCategory.fromJson(map),
    );
    final sessions = _decodeList(
      prefs.getString(_sessionsKey),
      (map) => FocusSession.fromJson(map),
    );

    AppSettings settings = const AppSettings();
    final settingsRaw = prefs.getString(_settingsKey);
    if (settingsRaw != null && settingsRaw.isNotEmpty) {
      try {
        settings =
            AppSettings.fromJson(jsonDecode(settingsRaw) as Map<String, dynamic>);
      } catch (_) {}
    }

    return StorageSnapshot(
      tasks: tasks,
      categories: categories.isEmpty
          ? List<TaskCategory>.from(TaskCategory.defaults)
          : categories,
      sessions: sessions,
      settings: settings,
    );
  }

  List<T> _decodeList<T>(
    String? raw,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(fromJson)
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveTasks(List<TaskItem> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(tasks.map((t) => t.toJson()).toList());
    await prefs.setString(_tasksKey, encoded);
  }

  Future<void> saveCategories(List<TaskCategory> categories) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(categories.map((c) => c.toJson()).toList());
    await prefs.setString(_categoriesKey, encoded);
  }

  Future<void> saveSessions(List<FocusSession> sessions) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(sessions.map((s) => s.toJson()).toList());
    await prefs.setString(_sessionsKey, encoded);
  }

  Future<void> saveSettings(AppSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_settingsKey, jsonEncode(settings.toJson()));
  }

  static List<TaskItem> createSampleTasks() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final inTwoDays = today.add(const Duration(days: 2));

    return [
      TaskItem(
        id: 'sample-1',
        title: 'Finalize quarterly project roadmap',
        notes: 'Confirm milestone dates, owners, and key deliverables before review.',
        categoryId: 'work',
        priority: TaskPriority.high,
        dueDate: today,
        dueHour: 11,
        dueMinute: 30,
        estimatedMinutes: 60,
        trackedMinutes: 25,
        createdAt: now.subtract(const Duration(hours: 5)),
        isSample: true,
        subtasks: const [
          SubTask(id: 'st-1', title: 'Review Q1 metrics', isCompleted: true),
          SubTask(id: 'st-2', title: 'Draft priority milestones', isCompleted: true),
          SubTask(id: 'st-3', title: 'Share summary deck', isCompleted: false),
        ],
      ),
      TaskItem(
        id: 'sample-2',
        title: 'Client invoice & proposal follow-up',
        notes: 'Send updated scope timeline and confirm kickoff call.',
        categoryId: 'freelance',
        priority: TaskPriority.high,
        dueDate: today,
        dueHour: 15,
        dueMinute: 0,
        estimatedMinutes: 30,
        trackedMinutes: 0,
        createdAt: now.subtract(const Duration(hours: 3)),
        isSample: true,
        subtasks: const [
          SubTask(id: 'st-4', title: 'Check billable hours log', isCompleted: true),
          SubTask(id: 'st-5', title: 'Send PDF invoice', isCompleted: false),
        ],
      ),
      TaskItem(
        id: 'sample-3',
        title: 'Weekly team sync preparation',
        notes: 'Write down 3 key updates and blockers to discuss.',
        categoryId: 'meetings',
        priority: TaskPriority.medium,
        dueDate: today,
        dueHour: 16,
        dueMinute: 30,
        estimatedMinutes: 20,
        trackedMinutes: 20,
        isCompleted: true,
        completedAt: now.subtract(const Duration(hours: 1)),
        createdAt: now.subtract(const Duration(days: 1)),
        recurrence: RecurrenceType.weekly,
        isSample: true,
      ),
      TaskItem(
        id: 'sample-4',
        title: 'Study System Design chapter 4',
        notes: 'Focus on caching strategies and read-through vs write-back.',
        categoryId: 'study',
        priority: TaskPriority.medium,
        dueDate: today,
        dueHour: 19,
        dueMinute: 0,
        estimatedMinutes: 45,
        trackedMinutes: 15,
        createdAt: now.subtract(const Duration(days: 1, hours: 2)),
        isSample: true,
      ),
      TaskItem(
        id: 'sample-5',
        title: 'Organize workspace & weekly goals',
        notes: 'Plan top 3 priorities for tomorrow morning.',
        categoryId: 'personal',
        priority: TaskPriority.low,
        dueDate: tomorrow,
        dueHour: 9,
        dueMinute: 30,
        estimatedMinutes: 15,
        createdAt: now.subtract(const Duration(days: 2)),
        recurrence: RecurrenceType.daily,
        isSample: true,
      ),
      TaskItem(
        id: 'sample-6',
        title: 'Review design mockups for mobile app',
        notes: 'Check contrast, spacing, and dark mode colors.',
        categoryId: 'freelance',
        priority: TaskPriority.medium,
        dueDate: inTwoDays,
        dueHour: 14,
        dueMinute: 0,
        estimatedMinutes: 45,
        createdAt: now.subtract(const Duration(days: 2, hours: 4)),
        isSample: true,
      ),
      TaskItem(
        id: 'sample-7',
        title: 'Complete expense reimbursement form',
        notes: 'Attach receipts from last week.',
        categoryId: 'work',
        priority: TaskPriority.low,
        dueDate: today.subtract(const Duration(days: 1)),
        estimatedMinutes: 15,
        isCompleted: true,
        completedAt: now.subtract(const Duration(days: 1, hours: 3)),
        createdAt: now.subtract(const Duration(days: 3)),
        isSample: true,
      ),
      TaskItem(
        id: 'sample-8',
        title: 'Read research article & save notes',
        notes: 'Highlight key takeaways into study folder.',
        categoryId: 'study',
        priority: TaskPriority.low,
        dueDate: today.subtract(const Duration(days: 2)),
        estimatedMinutes: 30,
        isCompleted: true,
        completedAt: now.subtract(const Duration(days: 2, hours: 2)),
        createdAt: now.subtract(const Duration(days: 4)),
        isSample: true,
      ),
    ];
  }

  static List<FocusSession> createSampleSessions() {
    final now = DateTime.now();
    return [
      FocusSession(
        id: 'fs-1',
        taskId: 'sample-1',
        taskTitle: 'Finalize quarterly project roadmap',
        categoryId: 'work',
        durationMinutes: 25,
        completedAt: now.subtract(const Duration(hours: 2)),
      ),
      FocusSession(
        id: 'fs-2',
        taskId: 'sample-4',
        taskTitle: 'Study System Design chapter 4',
        categoryId: 'study',
        durationMinutes: 15,
        completedAt: now.subtract(const Duration(days: 1, hours: 1)),
      ),
      FocusSession(
        id: 'fs-3',
        taskId: 'sample-3',
        taskTitle: 'Weekly team sync preparation',
        categoryId: 'meetings',
        durationMinutes: 20,
        completedAt: now.subtract(const Duration(days: 1, hours: 4)),
      ),
      FocusSession(
        id: 'fs-4',
        taskId: 'sample-2',
        taskTitle: 'Client invoice & proposal follow-up',
        categoryId: 'freelance',
        durationMinutes: 35,
        completedAt: now.subtract(const Duration(days: 2, hours: 2)),
      ),
      FocusSession(
        id: 'fs-5',
        taskId: 'sample-7',
        taskTitle: 'Complete expense reimbursement form',
        categoryId: 'work',
        durationMinutes: 25,
        completedAt: now.subtract(const Duration(days: 4, hours: 1)),
      ),
    ];
  }
}
