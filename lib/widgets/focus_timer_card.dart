import 'package:material_ui/material_ui.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import 'productivity_charts.dart';

class FocusTimerCard extends StatelessWidget {
  final AppController controller;

  const FocusTimerCard({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final activeColor = controller.isBreakMode ? palette.emerald : palette.indigo;
    final activeBg =
        controller.isBreakMode ? palette.emeraldContainer : palette.indigoContainer;
    final activeTasks = controller.allTasks.where((t) => !t.isCompleted).toList();
    final linked = controller.linkedTask;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: palette.surfaceCard,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: controller.timerRunning
              ? activeColor.withValues(alpha: 0.6)
              : palette.borderSubtle,
          width: controller.timerRunning ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: activeBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      controller.isBreakMode
                          ? Icons.coffee_rounded
                          : (controller.isStopwatch
                              ? Icons.av_timer_rounded
                              : Icons.center_focus_strong_rounded),
                      size: 14,
                      color: activeColor,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      controller.isBreakMode
                          ? 'Break Timer'
                          : (controller.isStopwatch
                              ? 'Stopwatch'
                              : 'Focus Timer'),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: activeColor,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${controller.todayFocusMinutes}m logged today',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: palette.emerald,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              ProgressRing(
                progress: controller.timerProgress,
                size: 108,
                strokeWidth: 9,
                trackColor: palette.surfaceSubtle,
                progressColor: activeColor,
                center: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      controller.formattedTimer,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                        color: palette.textPrimary,
                      ),
                    ),
                    Text(
                      controller.timerRunning
                          ? 'Running'
                          : (controller.elapsedSeconds > 0 ? 'Paused' : 'Ready'),
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: controller.timerRunning
                            ? activeColor
                            : palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Linked Task',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: palette.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: palette.surfaceSubtle,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: palette.borderSubtle),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String?>(
                          value: activeTasks.any((t) => t.id == linked?.id)
                              ? linked?.id
                              : null,
                          isExpanded: true,
                          hint: Text(
                            'No task linked',
                            style: TextStyle(
                              fontSize: 13,
                              color: palette.textSecondary,
                            ),
                          ),
                          icon: Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: palette.textSecondary,
                          ),
                          items: [
                            const DropdownMenuItem<String?>(
                              value: null,
                              child: Text(
                                'General focus session',
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: 13),
                              ),
                            ),
                            ...activeTasks.map(
                              (t) => DropdownMenuItem<String?>(
                                value: t.id,
                                child: Text(
                                  t.title,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 13),
                                ),
                              ),
                            ),
                          ],
                          onChanged: controller.linkTaskToTimer,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: controller.startOrPauseTimer,
                            style: FilledButton.styleFrom(
                              backgroundColor: activeColor,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: Icon(
                              controller.timerRunning
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              size: 20,
                            ),
                            label: Text(
                              controller.timerRunning ? 'Pause' : 'Start',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        if (controller.elapsedSeconds > 0 &&
                            !controller.isBreakMode)
                          IconButton.filledTonal(
                            tooltip: 'Log & finish session',
                            onPressed: () async {
                              final mins = await controller.finishAndLogTimer();
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      mins > 0
                                          ? 'Saved ${mins}m focus session!'
                                          : 'Session reset (less than 1 minute).',
                                    ),
                                  ),
                                );
                              }
                            },
                            icon: Icon(
                              Icons.check_rounded,
                              color: palette.emerald,
                            ),
                          ),
                        IconButton.filledTonal(
                          tooltip: 'Reset timer',
                          onPressed: controller.resetTimer,
                          icon: const Icon(Icons.refresh_rounded, size: 20),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _modePill(
                  context,
                  label: '${controller.settings.defaultFocusMinutes}m Focus',
                  selected: !controller.isBreakMode &&
                      !controller.isStopwatch &&
                      controller.targetSeconds ==
                          controller.settings.defaultFocusMinutes * 60,
                  onTap: () => controller.configureTimer(
                    minutes: controller.settings.defaultFocusMinutes,
                  ),
                ),
                _modePill(
                  context,
                  label: '15m Quick',
                  selected: !controller.isBreakMode &&
                      !controller.isStopwatch &&
                      controller.targetSeconds == 15 * 60,
                  onTap: () => controller.configureTimer(minutes: 15),
                ),
                _modePill(
                  context,
                  label: '45m Deep',
                  selected: !controller.isBreakMode &&
                      !controller.isStopwatch &&
                      controller.targetSeconds == 45 * 60,
                  onTap: () => controller.configureTimer(minutes: 45),
                ),
                _modePill(
                  context,
                  label: '${controller.settings.shortBreakMinutes}m Break',
                  selected: controller.isBreakMode,
                  color: palette.emerald,
                  onTap: () => controller.configureTimer(
                    minutes: controller.settings.shortBreakMinutes,
                    isBreak: true,
                  ),
                ),
                _modePill(
                  context,
                  label: 'Stopwatch',
                  selected: controller.isStopwatch,
                  onTap: () => controller.configureTimer(
                    minutes: 60,
                    stopwatch: true,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _modePill(
    BuildContext context, {
    required String label,
    required bool selected,
    required VoidCallback onTap,
    Color? color,
  }) {
    final palette = context.palette;
    final accent = color ?? palette.indigo;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        visualDensity: VisualDensity.compact,
        labelStyle: TextStyle(
          fontSize: 12,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? accent : palette.textSecondary,
        ),
        selectedColor: accent.withValues(alpha: 0.14),
        backgroundColor: palette.surfaceSubtle,
        side: BorderSide(color: selected ? accent : palette.borderSubtle),
        onSelected: (_) => onTap(),
      ),
    );
  }
}
