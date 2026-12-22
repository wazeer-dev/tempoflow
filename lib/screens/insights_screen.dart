import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../models/task_models.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../utils/icon_catalog.dart';
import '../widgets/productivity_charts.dart';

class InsightsScreen extends StatefulWidget {
  final AppController controller;

  const InsightsScreen({super.key, required this.controller});

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  bool _showFocusMinutes = false;

  String _formatMinutes(int mins) {
    if (mins < 60) return '${mins}m';
    final h = mins ~/ 60;
    final m = mins % 60;
    return m == 0 ? '${h}h' : '${h}h ${m}m';
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final palette = context.palette;
    final stats = c.lastSevenDaysStats;
    final catCounts = c.categoryTaskCounts;
    final prioCounts = c.priorityCounts;
    final total = c.totalCount == 0 ? 1 : c.totalCount;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Insights',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w800,
                color: palette.textPrimary,
              ),
            ),
            Text(
              'Your weekly productivity overview',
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
          // 2x2 KPI Grid
          Row(
            children: [
              Expanded(
                child: _kpiCard(
                  context,
                  label: 'Completed',
                  value: '${c.completedCount}',
                  subtitle: 'of ${c.totalCount} total tasks',
                  icon: Icons.check_circle_outline_rounded,
                  color: palette.emerald,
                  bg: palette.emeraldContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _kpiCard(
                  context,
                  label: 'Completion',
                  value: '${(c.completionRate * 100).round()}%',
                  subtitle: '${c.pendingCount} remaining',
                  icon: Icons.pie_chart_outline_rounded,
                  color: palette.indigo,
                  bg: palette.indigoContainer,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _kpiCard(
                  context,
                  label: 'Focus Time',
                  value: _formatMinutes(c.totalFocusMinutes),
                  subtitle: '${_formatMinutes(c.todayFocusMinutes)} today',
                  icon: Icons.timer_outlined,
                  color: palette.indigo,
                  bg: palette.indigoContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _kpiCard(
                  context,
                  label: 'Active Streak',
                  value: '${c.currentStreakDays}d',
                  subtitle: 'consecutive days',
                  icon: Icons.local_fire_department_rounded,
                  color: const Color(0xFFD97706),
                  bg: const Color(0xFFD97706).withValues(alpha: 0.14),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // 7-day Chart Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: palette.surfaceCard,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: palette.borderSubtle),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Text(
                        'Last 7 Days',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: palette.textPrimary,
                        ),
                      ),
                      SegmentedButton<bool>(
                        showSelectedIcon: false,
                        style: ButtonStyle(
                          visualDensity: VisualDensity.compact,
                          padding: WidgetStateProperty.all(
                            const EdgeInsets.symmetric(horizontal: 10),
                          ),
                        ),
                        segments: const [
                          ButtonSegment(value: false, label: Text('Tasks')),
                          ButtonSegment(value: true, label: Text('Focus')),
                        ],
                        selected: {_showFocusMinutes},
                        onSelectionChanged: (s) {
                          setState(() => _showFocusMinutes = s.first);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                WeeklyBarChart(
                  stats: stats,
                  showFocusMinutes: _showFocusMinutes,
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Priority Mix Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: palette.surfaceCard,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: palette.borderSubtle),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Priority Mix',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    height: 12,
                    child: c.totalCount == 0
                        ? Container(color: palette.surfaceSubtle)
                        : Row(
                            children: TaskPriority.values.map((p) {
                              final count = prioCounts[p] ?? 0;
                              if (count == 0) return const SizedBox.shrink();
                              return Expanded(
                                flex: count,
                                child: Container(color: p.color),
                              );
                            }).toList(),
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: TaskPriority.values.map((p) {
                    final count = prioCounts[p] ?? 0;
                    return Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: p.color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${p.label}: $count',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Category Breakdown
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: palette.surfaceCard,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: palette.borderSubtle),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'By Category',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 14),
                ...c.categories.map((cat) {
                  final count = catCounts[cat.id] ?? 0;
                  final frac = (count / total).clamp(0.0, 1.0);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Icon(
                              IconCatalog.getIcon(cat.iconKey),
                              size: 16,
                              color: cat.color,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              cat.name,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: palette.textPrimary,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '$count ${count == 1 ? 'task' : 'tasks'}',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: palette.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: c.totalCount == 0 ? 0 : frac,
                            minHeight: 7,
                            backgroundColor: palette.surfaceSubtle,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(cat.color),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Recent Focus Sessions
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: palette.surfaceCard,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: palette.borderSubtle),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Recent Focus Sessions',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                if (c.sessions.isEmpty)
                  Text(
                    'Start a timer from Schedule or any task card to track focus sessions.',
                    style: TextStyle(
                      fontSize: 13,
                      color: palette.textSecondary,
                    ),
                  )
                else
                  ...c.sessions.take(6).map((s) {
                    final cat = c.getCategoryById(s.categoryId);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: cat.color.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              IconCatalog.getIcon(cat.iconKey),
                              size: 16,
                              color: cat.color,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.taskTitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: palette.textPrimary,
                                  ),
                                ),
                                Text(
                                  DateFormat('MMM d · h:mm a')
                                      .format(s.completedAt),
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: palette.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: palette.emeraldContainer,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${s.durationMinutes}m',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: palette.emerald,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _kpiCard(
    BuildContext context, {
    required String label,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
    required Color bg,
  }) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: palette.surfaceCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: palette.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: palette.textPrimary,
            ),
          ),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 11.5,
              color: palette.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
