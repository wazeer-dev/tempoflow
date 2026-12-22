import 'dart:async';
import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import '../models/task_models.dart';
import '../services/storage_service.dart';

class DayStat {
  final DateTime date;
  final int completedTasks;
  final int focusMinutes;

  const DayStat({
    required this.date,
    required this.completedTasks,
    required this.focusMinutes,
  });
}

class AppController extends ChangeNotifier {
  final StorageService _storage = StorageService();

  bool _isLoaded = false;
  bool get isLoaded => _isLoaded;

  List<TaskItem> _tasks = [];
  List<TaskCategory> _categories = List<TaskCategory>.from(TaskCategory.defaults);
  List<FocusSession> _sessions = [];
  AppSettings _settings = const AppSettings();

  TaskFilter _filter = TaskFilter.all;
  String? _selectedCategoryId;
  TaskSort _sort = TaskSort.smart;
  String _searchQuery = '';
  int _activeTabIndex = 0;

  // Timer state
  Timer? _timer;
  bool _timerRunning = false;
  bool _isStopwatch = false;
  bool _isBreakMode = false;
  int _targetSeconds = 25 * 60;
  int _remainingSeconds = 25 * 60;
  int _elapsedSeconds = 0;
  String? _linkedTaskId;
  String? _lastCompletedTimerMessage;

  // Getters
  List<TaskItem> get allTasks => List.unmodifiable(_tasks);
  List<TaskCategory> get categories => List.unmodifiable(_categories);
  List<FocusSession> get sessions => List.unmodifiable(_sessions);
  AppSettings get settings => _settings;

  TaskFilter get filter => _filter;
  String? get selectedCategoryId => _selectedCategoryId;
  TaskSort get sort => _sort;
  String get searchQuery => _searchQuery;
  int get activeTabIndex => _activeTabIndex;

  bool get timerRunning => _timerRunning;
  bool get isStopwatch => _isStopwatch;
  bool get isBreakMode => _isBreakMode;
  int get targetSeconds => _targetSeconds;
  int get remainingSeconds => _remainingSeconds;
  int get elapsedSeconds => _elapsedSeconds;
  String? get linkedTaskId => _linkedTaskId;
  String? get lastCompletedTimerMessage => _lastCompletedTimerMessage;

  bool get hasSampleTasks => _tasks.any((t) => t.isSample);

  TaskItem? get linkedTask {
    if (_linkedTaskId == null) return null;
    for (final t in _tasks) {
      if (t.id == _linkedTaskId) return t;
    }
    return null;
  }

  double get timerProgress {
    if (_isStopwatch) {
      return ((_elapsedSeconds % 3600) / 3600).clamp(0.0, 1.0);
    }
    if (_targetSeconds <= 0) return 0;
    return (1.0 - (_remainingSeconds / _targetSeconds)).clamp(0.0, 1.0);
  }

  String get formattedTimer {
    final seconds = _isStopwatch ? _elapsedSeconds : _remainingSeconds;
    final mins = seconds ~/ 60;
    final secs = seconds % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  bool get isTimerActive => _timerRunning || _elapsedSeconds > 0;

  Future<void> init() async {
    final snapshot = await _storage.load();
    _tasks = snapshot.tasks;
    _categories = snapshot.categories;
    _sessions = snapshot.sessions;
    _settings = snapshot.settings;
    _targetSeconds = _settings.defaultFocusMinutes * 60;
    _remainingSeconds = _targetSeconds;
    _isLoaded = true;
    notifyListeners();
  }

  String _genId(String prefix) =>
      '$prefix-${DateTime.now().microsecondsSinceEpoch}';

  TaskCategory getCategoryById(String id) {
    for (final cat in _categories) {
      if (cat.id == id) return cat;
    }
    return _categories.isNotEmpty
        ? _categories.first
        : TaskCategory.defaults.first;
  }

  void setTab(int index) {
    if (_activeTabIndex == index) return;
    _activeTabIndex = index;
    notifyListeners();
  }

  void setFilter(TaskFilter value) {
    _filter = value;
    notifyListeners();
  }

  void setCategoryFilter(String? categoryId) {
    _selectedCategoryId = categoryId;
    notifyListeners();
  }

  void setSort(TaskSort value) {
    _sort = value;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void clearTimerMessage() {
    _lastCompletedTimerMessage = null;
  }

  List<TaskItem> get filteredTasks {
    final q = _searchQuery.trim().toLowerCase();
    final result = _tasks.where((task) {
      if (_selectedCategoryId != null &&
          task.categoryId != _selectedCategoryId) {
        return false;
      }
      if (q.isNotEmpty) {
        final matchTitle = task.title.toLowerCase().contains(q);
        final matchNotes = task.notes.toLowerCase().contains(q);
        final catName = getCategoryById(task.categoryId).name.toLowerCase();
        if (!matchTitle && !matchNotes && !catName.contains(q)) {
          return false;
        }
      }
      switch (_filter) {
        case TaskFilter.all:
          if (!_settings.showCompletedOnHome && task.isCompleted) return false;
          return true;
        case TaskFilter.today:
          return task.isDueToday;
        case TaskFilter.upcoming:
          return task.isUpcoming;
        case TaskFilter.overdue:
          return task.isOverdue;
        case TaskFilter.completed:
          return task.isCompleted;
      }
    }).toList();

    result.sort((a, b) {
      // Incomplete tasks always precede completed tasks unless viewing completed
      if (_filter != TaskFilter.completed && a.isCompleted != b.isCompleted) {
        return a.isCompleted ? 1 : -1;
      }
      switch (_sort) {
        case TaskSort.smart:
          final ad = a.dueDateTime;
          final bd = b.dueDateTime;
          if (ad != null && bd != null) {
            final cmp = ad.compareTo(bd);
            if (cmp != 0) return cmp;
          } else if (ad != null && bd == null) {
            return -1;
          } else if (ad == null && bd != null) {
            return 1;
          }
          final pCmp = a.priority.sortWeight.compareTo(b.priority.sortWeight);
          if (pCmp != 0) return pCmp;
          return b.createdAt.compareTo(a.createdAt);
        case TaskSort.priority:
          final pCmp = a.priority.sortWeight.compareTo(b.priority.sortWeight);
          if (pCmp != 0) return pCmp;
          final ad = a.dueDateTime;
          final bd = b.dueDateTime;
          if (ad != null && bd != null) return ad.compareTo(bd);
          if (ad != null) return -1;
          if (bd != null) return 1;
          return b.createdAt.compareTo(a.createdAt);
        case TaskSort.newest:
          return b.createdAt.compareTo(a.createdAt);
        case TaskSort.duration:
          return b.estimatedMinutes.compareTo(a.estimatedMinutes);
      }
    });

    return result;
  }

  List<TaskItem> tasksForDate(DateTime date) {
    final list = _tasks.where((t) {
      if (t.dueDate == null) return false;
      return t.dueDate!.year == date.year &&
          t.dueDate!.month == date.month &&
          t.dueDate!.day == date.day;
    }).toList();
    list.sort((a, b) {
      if (a.isCompleted != b.isCompleted) {
        return a.isCompleted ? 1 : -1;
      }
      if (a.hasDueTime && b.hasDueTime) {
        final am = a.dueHour! * 60 + a.dueMinute!;
        final bm = b.dueHour! * 60 + b.dueMinute!;
        if (am != bm) return am.compareTo(bm);
      } else if (a.hasDueTime) {
        return -1;
      } else if (b.hasDueTime) {
        return 1;
      }
      return a.priority.sortWeight.compareTo(b.priority.sortWeight);
    });
    return list;
  }

  // Task CRUD
  Future<void> addTask({
    required String title,
    String notes = '',
    required String categoryId,
    TaskPriority priority = TaskPriority.medium,
    DateTime? dueDate,
    int? dueHour,
    int? dueMinute,
    int estimatedMinutes = 30,
    RecurrenceType recurrence = RecurrenceType.none,
    List<SubTask> subtasks = const [],
  }) async {
    final task = TaskItem(
      id: _genId('task'),
      title: title.trim(),
      notes: notes.trim(),
      categoryId: categoryId,
      priority: priority,
      dueDate: dueDate,
      dueHour: dueDate != null ? dueHour : null,
      dueMinute: dueDate != null ? dueMinute : null,
      estimatedMinutes: estimatedMinutes,
      createdAt: DateTime.now(),
      recurrence: recurrence,
      subtasks: subtasks,
    );
    _tasks = [task, ..._tasks];
    await _storage.saveTasks(_tasks);
    notifyListeners();
  }

  Future<void> updateTask(TaskItem updated) async {
    final idx = _tasks.indexWhere((t) => t.id == updated.id);
    if (idx == -1) return;
    _tasks[idx] = updated.copyWith(isSample: false);
    await _storage.saveTasks(_tasks);
    notifyListeners();
  }

  Future<TaskItem?> deleteTask(String id) async {
    final idx = _tasks.indexWhere((t) => t.id == id);
    if (idx == -1) return null;
    final removed = _tasks.removeAt(idx);
    if (_linkedTaskId == id) {
      _linkedTaskId = null;
    }
    await _storage.saveTasks(_tasks);
    notifyListeners();
    return removed;
  }

  Future<void> restoreTask(TaskItem task) async {
    _tasks = [task, ..._tasks];
    await _storage.saveTasks(_tasks);
    notifyListeners();
  }

  Future<void> duplicateTask(TaskItem task) async {
    final copy = task.copyWith(
      id: _genId('task'),
      title: '${task.title} (Copy)',
      isCompleted: false,
      clearCompletedAt: true,
      trackedMinutes: 0,
      createdAt: DateTime.now(),
      isSample: false,
      subtasks: task.subtasks
          .map((s) => s.copyWith(id: _genId('st'), isCompleted: false))
          .toList(),
    );
    _tasks = [copy, ..._tasks];
    await _storage.saveTasks(_tasks);
    notifyListeners();
  }

  Future<bool> toggleTaskComplete(String id) async {
    final idx = _tasks.indexWhere((t) => t.id == id);
    if (idx == -1) return false;
    final current = _tasks[idx];
    final nextDone = !current.isCompleted;
    _tasks[idx] = current.copyWith(
      isCompleted: nextDone,
      completedAt: nextDone ? DateTime.now() : null,
      clearCompletedAt: !nextDone,
    );

    bool spawnedNext = false;
    if (nextDone &&
        current.recurrence != RecurrenceType.none &&
        current.dueDate != null) {
      final nextDate = _nextOccurrence(current.dueDate!, current.recurrence);
      final recurringCopy = current.copyWith(
        id: _genId('task'),
        dueDate: nextDate,
        isCompleted: false,
        clearCompletedAt: true,
        trackedMinutes: 0,
        createdAt: DateTime.now(),
        isSample: false,
        subtasks: current.subtasks
            .map((s) => s.copyWith(id: _genId('st'), isCompleted: false))
            .toList(),
      );
      _tasks = [recurringCopy, ..._tasks];
      spawnedNext = true;
    }

    await _storage.saveTasks(_tasks);
    notifyListeners();
    return spawnedNext;
  }

  DateTime _nextOccurrence(DateTime base, RecurrenceType type) {
    final day = DateTime(base.year, base.month, base.day);
    switch (type) {
      case RecurrenceType.none:
        return day;
      case RecurrenceType.daily:
        return day.add(const Duration(days: 1));
      case RecurrenceType.weekdays:
        var next = day.add(const Duration(days: 1));
        while (next.weekday == DateTime.saturday ||
            next.weekday == DateTime.sunday) {
          next = next.add(const Duration(days: 1));
        }
        return next;
      case RecurrenceType.weekly:
        return day.add(const Duration(days: 7));
    }
  }

  Future<void> toggleSubtask(String taskId, String subtaskId) async {
    final idx = _tasks.indexWhere((t) => t.id == taskId);
    if (idx == -1) return;
    final task = _tasks[idx];
    final nextSubs = task.subtasks.map((s) {
      if (s.id == subtaskId) return s.copyWith(isCompleted: !s.isCompleted);
      return s;
    }).toList();
    _tasks[idx] = task.copyWith(subtasks: nextSubs);
    await _storage.saveTasks(_tasks);
    notifyListeners();
  }

  Future<void> clearCompletedTasks() async {
    _tasks = _tasks.where((t) => !t.isCompleted).toList();
    await _storage.saveTasks(_tasks);
    notifyListeners();
  }

  Future<void> clearSampleTasks() async {
    _tasks = _tasks.where((t) => !t.isSample).toList();
    await _storage.saveTasks(_tasks);
    notifyListeners();
  }

  Future<void> restoreSampleData() async {
    final samples = StorageService.createSampleTasks();
    final sampleIds = samples.map((s) => s.id).toSet();
    final existingCustom = _tasks.where((t) => !sampleIds.contains(t.id));
    _tasks = [...samples, ...existingCustom];

    final sampleSessions = StorageService.createSampleSessions();
    final sampleSessionIds = sampleSessions.map((s) => s.id).toSet();
    final existingSessions =
        _sessions.where((s) => !sampleSessionIds.contains(s.id));
    _sessions = [...sampleSessions, ...existingSessions];

    await _storage.saveTasks(_tasks);
    await _storage.saveSessions(_sessions);
    notifyListeners();
  }

  // Categories
  Future<void> addCategory({
    required String name,
    required int colorValue,
    required String iconKey,
  }) async {
    final cat = TaskCategory(
      id: _genId('cat'),
      name: name.trim(),
      colorValue: colorValue,
      iconKey: iconKey,
      isCustom: true,
    );
    _categories = [..._categories, cat];
    await _storage.saveCategories(_categories);
    notifyListeners();
  }

  Future<void> deleteCategory(String categoryId) async {
    if (_categories.length <= 1) return;
    _categories = _categories.where((c) => c.id != categoryId).toList();
    final fallbackId = _categories.first.id;
    _tasks = _tasks.map((t) {
      if (t.categoryId == categoryId) {
        return t.copyWith(categoryId: fallbackId);
      }
      return t;
    }).toList();
    if (_selectedCategoryId == categoryId) {
      _selectedCategoryId = null;
    }
    await _storage.saveCategories(_categories);
    await _storage.saveTasks(_tasks);
    notifyListeners();
  }

  // Settings
  Future<void> updateSettings(AppSettings updated) async {
    final focusChanged =
        updated.defaultFocusMinutes != _settings.defaultFocusMinutes;
    _settings = updated;
    if (focusChanged && !_timerRunning && _elapsedSeconds == 0 && !_isBreakMode && !_isStopwatch) {
      _targetSeconds = updated.defaultFocusMinutes * 60;
      _remainingSeconds = _targetSeconds;
    }
    await _storage.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> toggleThemeQuick() async {
    final nextMode = switch (_settings.themeMode) {
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.light,
      ThemeMode.system => ThemeMode.dark,
    };
    await updateSettings(_settings.copyWith(themeMode: nextMode));
  }

  // Focus Timer Controls
  void configureTimer({
    required int minutes,
    bool isBreak = false,
    bool stopwatch = false,
  }) {
    _timer?.cancel();
    _timerRunning = false;
    _isStopwatch = stopwatch;
    _isBreakMode = isBreak;
    _elapsedSeconds = 0;
    _targetSeconds = minutes * 60;
    _remainingSeconds = _targetSeconds;
    notifyListeners();
  }

  void linkTaskToTimer(String? taskId) {
    _linkedTaskId = taskId;
    notifyListeners();
  }

  void startTimerForTask(TaskItem task) {
    _linkedTaskId = task.id;
    if (!_timerRunning) {
      final mins = _settings.defaultFocusMinutes;
      _isStopwatch = false;
      _isBreakMode = false;
      _elapsedSeconds = 0;
      _targetSeconds = mins * 60;
      _remainingSeconds = _targetSeconds;
    }
    _activeTabIndex = 1; // Switch to Schedule & Focus tab
    startOrPauseTimer();
  }

  void startOrPauseTimer() {
    if (_timerRunning) {
      _timer?.cancel();
      _timerRunning = false;
      notifyListeners();
      return;
    }

    _timerRunning = true;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_isStopwatch) {
        _elapsedSeconds += 1;
        notifyListeners();
      } else {
        if (_remainingSeconds > 1) {
          _remainingSeconds -= 1;
          _elapsedSeconds += 1;
          notifyListeners();
        } else {
          _remainingSeconds = 0;
          _elapsedSeconds += 1;
          _timer?.cancel();
          _timerRunning = false;
          _completeActiveSession(autoCompleted: true);
        }
      }
    });
    notifyListeners();
  }

  void resetTimer() {
    _timer?.cancel();
    _timerRunning = false;
    _elapsedSeconds = 0;
    _remainingSeconds = _targetSeconds;
    notifyListeners();
  }

  Future<int> finishAndLogTimer() async {
    _timer?.cancel();
    _timerRunning = false;
    return _completeActiveSession(autoCompleted: false);
  }

  Future<int> _completeActiveSession({required bool autoCompleted}) async {
    final loggedMinutes = _elapsedSeconds < 60
        ? (autoCompleted ? (_targetSeconds ~/ 60).clamp(1, 180) : 0)
        : (_elapsedSeconds / 60).round().clamp(1, 360);

    final linked = linkedTask;
    if (loggedMinutes > 0 && !_isBreakMode) {
      final session = FocusSession(
        id: _genId('fs'),
        taskId: linked?.id,
        taskTitle: linked?.title ?? 'Focused Work Session',
        categoryId: linked?.categoryId ??
            (_categories.isNotEmpty ? _categories.first.id : 'work'),
        durationMinutes: loggedMinutes,
        completedAt: DateTime.now(),
        isBreak: false,
      );
      _sessions = [session, ..._sessions];
      await _storage.saveSessions(_sessions);

      if (linked != null) {
        final idx = _tasks.indexWhere((t) => t.id == linked.id);
        if (idx != -1) {
          _tasks[idx] = _tasks[idx].copyWith(
            trackedMinutes: _tasks[idx].trackedMinutes + loggedMinutes,
          );
          await _storage.saveTasks(_tasks);
        }
      }
      _lastCompletedTimerMessage =
          'Logged ${loggedMinutes}m focus${linked != null ? ' on "${linked.title}"' : ''}.';
    } else if (_isBreakMode && autoCompleted) {
      _lastCompletedTimerMessage = 'Break complete! Ready for the next task.';
    }

    _elapsedSeconds = 0;
    _remainingSeconds = _targetSeconds;
    notifyListeners();
    return loggedMinutes;
  }

  // Stats & Insights
  int get totalCount => _tasks.length;
  int get completedCount => _tasks.where((t) => t.isCompleted).length;
  int get pendingCount => _tasks.where((t) => !t.isCompleted).length;
  int get overdueCount => _tasks.where((t) => t.isOverdue).length;

  int get todayTotalCount => _tasks.where((t) => t.isDueToday).length;
  int get todayCompletedCount =>
      _tasks.where((t) => t.isDueToday && t.isCompleted).length;

  int get completedTodayAnyCount {
    final now = DateTime.now();
    return _tasks.where((t) {
      final c = t.completedAt;
      if (!t.isCompleted || c == null) return false;
      return c.year == now.year && c.month == now.month && c.day == now.day;
    }).length;
  }

  int get todayFocusMinutes {
    final now = DateTime.now();
    return _sessions
        .where((s) =>
            !s.isBreak &&
            s.completedAt.year == now.year &&
            s.completedAt.month == now.month &&
            s.completedAt.day == now.day)
        .fold(0, (sum, s) => sum + s.durationMinutes);
  }

  int get totalFocusMinutes => _sessions
      .where((s) => !s.isBreak)
      .fold(0, (sum, s) => sum + s.durationMinutes);

  double get completionRate =>
      _tasks.isEmpty ? 0.0 : completedCount / _tasks.length;

  int get currentStreakDays {
    final activeDays = <String>{};
    for (final t in _tasks) {
      if (t.isCompleted && t.completedAt != null) {
        final d = t.completedAt!;
        activeDays.add('${d.year}-${d.month}-${d.day}');
      }
    }
    for (final s in _sessions) {
      if (!s.isBreak) {
        final d = s.completedAt;
        activeDays.add('${d.year}-${d.month}-${d.day}');
      }
    }
    if (activeDays.isEmpty) return 0;

    final now = DateTime.now();
    var cursor = DateTime(now.year, now.month, now.day);
    final todayKey = '${cursor.year}-${cursor.month}-${cursor.day}';
    if (!activeDays.contains(todayKey)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    int streak = 0;
    while (activeDays.contains('${cursor.year}-${cursor.month}-${cursor.day}')) {
      streak += 1;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  List<DayStat> get lastSevenDaysStats {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return List.generate(7, (i) {
      final date = today.subtract(Duration(days: 6 - i));
      final done = _tasks.where((t) {
        final c = t.completedAt;
        if (!t.isCompleted || c == null) return false;
        return c.year == date.year &&
            c.month == date.month &&
            c.day == date.day;
      }).length;
      final mins = _sessions
          .where((s) =>
              !s.isBreak &&
              s.completedAt.year == date.year &&
              s.completedAt.month == date.month &&
              s.completedAt.day == date.day)
          .fold(0, (sum, s) => sum + s.durationMinutes);
      return DayStat(date: date, completedTasks: done, focusMinutes: mins);
    });
  }

  Map<TaskPriority, int> get priorityCounts {
    final map = <TaskPriority, int>{
      TaskPriority.high: 0,
      TaskPriority.medium: 0,
      TaskPriority.low: 0,
    };
    for (final t in _tasks) {
      map[t.priority] = (map[t.priority] ?? 0) + 1;
    }
    return map;
  }

  Map<String, int> get categoryTaskCounts {
    final map = <String, int>{};
    for (final c in _categories) {
      map[c.id] = 0;
    }
    for (final t in _tasks) {
      map[t.categoryId] = (map[t.categoryId] ?? 0) + 1;
    }
    return map;
  }

  // Backup / Export / Import
  String exportJson() {
    final payload = {
      'app': 'TempoFlow',
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'categories': _categories.map((c) => c.toJson()).toList(),
      'tasks': _tasks.map((t) => t.toJson()).toList(),
      'sessions': _sessions.map((s) => s.toJson()).toList(),
      'settings': _settings.toJson(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  Future<int> importJson(String rawJson) async {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid backup JSON format.');
    }
    final rawTasks = decoded['tasks'];
    if (rawTasks is! List) {
      throw const FormatException('Backup JSON is missing a "tasks" list.');
    }
    final importedTasks = rawTasks
        .whereType<Map<String, dynamic>>()
        .map(TaskItem.fromJson)
        .toList();

    final rawCategories = decoded['categories'];
    if (rawCategories is List) {
      final parsedCats = rawCategories
          .whereType<Map<String, dynamic>>()
          .map(TaskCategory.fromJson)
          .toList();
      if (parsedCats.isNotEmpty) {
        _categories = parsedCats;
        await _storage.saveCategories(_categories);
      }
    }

    final rawSessions = decoded['sessions'];
    if (rawSessions is List) {
      _sessions = rawSessions
          .whereType<Map<String, dynamic>>()
          .map(FocusSession.fromJson)
          .toList();
      await _storage.saveSessions(_sessions);
    }

    _tasks = importedTasks;
    await _storage.saveTasks(_tasks);
    notifyListeners();
    return importedTasks.length;
  }

  Future<void> resetAllData() async {
    _timer?.cancel();
    _timerRunning = false;
    _elapsedSeconds = 0;
    _linkedTaskId = null;
    _tasks = [];
    _sessions = [];
    _categories = List<TaskCategory>.from(TaskCategory.defaults);
    _settings = const AppSettings();
    _targetSeconds = _settings.defaultFocusMinutes * 60;
    _remainingSeconds = _targetSeconds;
    _selectedCategoryId = null;
    _filter = TaskFilter.all;
    _searchQuery = '';

    await _storage.saveTasks(_tasks);
    await _storage.saveSessions(_sessions);
    await _storage.saveCategories(_categories);
    await _storage.saveSettings(_settings);
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
