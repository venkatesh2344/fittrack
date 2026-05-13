import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:fitos/modules/home/weight_controller.dart';
import 'package:fitos/modules/home/weight_entry.dart';
import 'package:fitos/modules/settings/settings_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;
  final bool isDarkMode;

  const HomeScreen({
    super.key,
    required this.onToggleTheme,
    required this.isDarkMode,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final WeightController controller = Get.put(WeightController());
  bool showAll = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Fitos'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(widget.isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: widget.onToggleTheme,
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Get.to(() => const SettingsScreen()),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.weightList.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.monitor_weight_outlined,
                  size: 100,
                  color: theme.colorScheme.primary.withValues(alpha: 0.5),
                ),
                const SizedBox(height: 16),
                Text(
                  'No weights logged yet',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  'Tap + in the bottom bar to start tracking 💪',
                  style: theme.textTheme.bodyMedium!.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          );
        }

        final sortedList = controller.weightList.toList()
          ..sort((a, b) => b.date.compareTo(a.date));
        final displayList = showAll ? sortedList : sortedList.take(5).toList();

        final latest = sortedList.first;
        final prev = sortedList.length > 1 ? sortedList[1] : null;
        final change = prev != null ? latest.weight - prev.weight : 0;

        final goal = controller.goalWeight.value;

        // determine whether goal is gain or loss
        final bool isGainGoal = goal != null ? goal > latest.weight : false;


        // now interpret the color/icon based on goal type
        final bool isPositiveChange = change > 0;

        final changeIcon = isPositiveChange
            ? Icons.trending_up
            : Icons.trending_down;

        final changeColor = isGainGoal
            ? (isPositiveChange ? Colors.green : Colors.red) // for gain goals
            : (isPositiveChange ? Colors.red : Colors.green); // for loss goals

        return SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ---------- Summary ----------
              Container(
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: theme.colorScheme.primary.withOpacity(0.08),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                  border: Border.all(color: theme.colorScheme.primary.withOpacity(0.05)),
                ),
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _summaryItem(
                      context,
                      title: "Current",
                      value: "${latest.weight.toStringAsFixed(1)} kg",
                      icon: Icons.monitor_weight_rounded,
                      color: theme.colorScheme.primary,
                    ),
                    _summaryItem(
                      context,
                      title: "Change",
                      value:
                          "${change >= 0 ? '+' : ''}${change.toStringAsFixed(1)} kg",
                      icon: changeIcon,
                      color: changeColor,
                    ),
                    _summaryItem(
                      context,
                      title: "Updated",
                      value:
                          "${latest.date.day}/${latest.date.month}",
                      icon: Icons.calendar_today_rounded,
                      color: theme.colorScheme.secondary,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // ---------- Goal ----------
              Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  leading: const Icon(Icons.flag),
                  title: Text(
                    goal != null
                        ? "Goal: ${goal.toStringAsFixed(1)} kg"
                        : "No goal set",
                    style: theme.textTheme.titleMedium,
                  ),
                  subtitle: goal != null
                      ? Builder(
                          builder: (_) {
                            final double latestWeight =
                                latest.weight; // non-null
                            final double goalWeight =
                                goal; // force non-null since we checked above
                            final double remaining = (goalWeight - latestWeight)
                                .abs();

                            // Use previous weight if available, else fallback to latest
                            final double? previousWeight = prev?.weight;
                            final bool isGainGoal = previousWeight != null
                                ? goalWeight > previousWeight
                                : goalWeight > latestWeight;

                            final bool isGoalAchieved = isGainGoal
                                ? latestWeight >=
                                      goalWeight // gain goal achieved
                                : latestWeight <=
                                      goalWeight; // loss goal achieved

                            if (isGoalAchieved) {
                              return const Text(
                                "🎯 Goal achieved!",
                                style: TextStyle(color: Colors.green),
                              );
                            } else if (isGainGoal) {
                              // Weight gain goal
                              return Text(
                                "${remaining.toStringAsFixed(1)} kg to gain",
                                style: const TextStyle(
                                  color: Colors.blueAccent,
                                ),
                              );
                            } else {
                              // Weight loss goal
                              return Text(
                                "${remaining.toStringAsFixed(1)} kg to lose",
                                style: const TextStyle(color: Colors.redAccent),
                              );
                            }
                          },
                        )
                      : null,
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'set') _showSetGoalDialog(context);
                      if (value == 'remove') controller.removeGoal();
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(
                        value: 'set',
                        child: Text('Edit Goal'),
                      ),
                      if (goal != null)
                        const PopupMenuItem(
                          value: 'remove',
                          child: Text('Remove Goal'),
                        ),
                    ],
                  ),
                ),
              ),

              // ---------- Gym-Style Weight Chart ----------
              Card(
                elevation: 4,
                shadowColor: Colors.black26,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    height: size.height * 0.35,
                    child: SfCartesianChart(
                      backgroundColor: Colors.transparent,
                      plotAreaBorderWidth: 0,
                      title: ChartTitle(
                        text: 'Progress Tracker',
                        textStyle: TextStyle(
                          fontWeight: FontWeight.w900,
                          color: theme.brightness == Brightness.dark
                              ? Colors.white
                              : Colors.black87,
                          fontSize: 18,
                        ),
                      ),

                      tooltipBehavior: TooltipBehavior(
                        enable: true,
                        color: Colors
                            .transparent, // 👈 disables default Syncfusion background
                        builder:
                            (
                              dynamic data,
                              dynamic point,
                              dynamic series,
                              int pointIndex,
                              int seriesIndex,
                            ) {
                              final entry = data as WeightEntry;

                              return Material(
                                color: Colors
                                    .transparent, // background handled below
                                elevation: 6, // 👈 adds soft shadow
                                borderRadius: BorderRadius.circular(8),
                                shadowColor: theme.colorScheme.primary
                                    .withValues(alpha: 0.3), // theme-aware shadow
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    color: theme
                                        .colorScheme
                                        .surface, // 👈 your tooltip background
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        // 📅 Date Row
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.calendar_today,
                                              color:
                                                  theme.colorScheme.onSurface,
                                              size: 18,
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              '${entry.date.day}/${entry.date.month}/${entry.date.year}',
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color:
                                                    theme.colorScheme.onSurface,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        // 🏋️ Weight Row
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.fitness_center,
                                              color: theme.colorScheme.primary,
                                              size: 18,
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              '${entry.weight.toStringAsFixed(1)} kg',
                                              style: TextStyle(
                                                color:
                                                    theme.colorScheme.primary,
                                                fontWeight: FontWeight.w700,
                                                fontSize: 14,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                      ),

                      primaryXAxis: CategoryAxis(
                        labelRotation: 45,
                        labelStyle: TextStyle(
                          color: theme.colorScheme.onSurface.withValues(alpha:
                            0.7,
                          ),
                          fontWeight: FontWeight.w600,
                        ),
                        majorGridLines: const MajorGridLines(width: 0),
                      ),
                      primaryYAxis: NumericAxis(
                        labelStyle: TextStyle(
                          color: theme.colorScheme.onSurface.withValues(alpha:
                            0.7,
                          ),
                          fontWeight: FontWeight.w600,
                        ),
                        majorGridLines: MajorGridLines(
                          width: 0.3,
                          color: theme.colorScheme.onSurface.withValues(alpha:
                            0.1,
                          ),
                        ),
                      ),
                      series: <CartesianSeries>[
                        // 💪 Weight Area
                        AreaSeries<WeightEntry, String>(
                          dataSource: sortedList.reversed.toList(),
                          xValueMapper: (e, _) =>
                              '${e.date.day}/${e.date.month}',
                          yValueMapper: (e, _) => e.weight,
                          name: 'Weight',
                          borderWidth: 3,
                          borderColor: theme.brightness == Brightness.dark
                              ? Colors.cyanAccent
                              : theme.colorScheme.primary,
                          gradient: LinearGradient(
                            colors: theme.brightness == Brightness.dark
                                ? [
                                    Colors.cyanAccent.withValues(alpha: 0.4),
                                    Colors.transparent,
                                  ]
                                : [
                                    theme.colorScheme.primary.withValues(alpha: 0.4),
                                    Colors.transparent,
                                  ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                          markerSettings: MarkerSettings(
                            isVisible: true,
                            height: 10,
                            width: 10,
                            shape: DataMarkerType.circle,
                            borderWidth: 2,
                            borderColor: theme.brightness == Brightness.dark
                                ? Colors.white
                                : Colors.black87,
                          ),
                          pointColorMapper: (WeightEntry e, int index) {
                            final previousWeight = index < sortedList.length - 1
                                ? sortedList.reversed.toList()[index + 1].weight
                                : e.weight;

                            if (theme.brightness == Brightness.dark) {
                              if (e.weight > previousWeight) {
                                return Colors.redAccent; // gained
                              }
                              if (e.weight < previousWeight) {
                                return Colors.greenAccent; // lost
                              }
                              return Colors.cyanAccent; // same
                            } else {
                              if (e.weight > previousWeight) {
                                return Colors.green.shade700; // gained
                              }
                              if (e.weight < previousWeight) {
                                return Colors.red.shade700; // lost
                              }
                              return Colors.blue.shade700; // same
                            }
                          },
                        ),

                        // 🎯 Goal Line
                        if (goal != null)
                          LineSeries<WeightEntry, String>(
                            dataSource: sortedList
                                .map(
                                  (e) =>
                                      WeightEntry(date: e.date, weight: goal),
                                )
                                .toList(),
                            xValueMapper: (e, _) =>
                                '${e.date.day}/${e.date.month}',
                            yValueMapper: (e, _) => e.weight,
                            color: goal < latest.weight
                                ? (theme.brightness == Brightness.dark
                                      ? Colors.redAccent
                                      : Colors.red.shade700)
                                : (theme.brightness == Brightness.dark
                                      ? Colors.greenAccent
                                      : Colors.green.shade700),
                            dashArray: const [8, 4],
                            width: 2.5,
                            name: goal < latest.weight
                                ? 'Goal (Loss)'
                                : 'Goal (Gain)',
                            enableTooltip: false,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // ---------- Logs ----------
              Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.center,
                    child: Text(
                      'Recent Entries',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      '${sortedList.length} logs',
                      style: theme.textTheme.bodySmall!.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              ListView.builder(
                itemCount: displayList.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemBuilder: (context, index) {
                  final entry = displayList[index];
                  final previousWeight = index < sortedList.length - 1
                      ? sortedList[index + 1].weight
                      : entry.weight;

                  final difference = entry.weight - previousWeight;
                  final trendIcon = difference > 0
                      ? Icons.trending_up
                      : difference < 0
                      ? Icons.trending_down
                      : Icons.remove;
                  final trendColor = difference > 0
                      ? Colors.red
                      : difference < 0
                      ? Colors.green
                      : Colors.grey;

                  return Dismissible(
                    key: ValueKey(entry.date.toIso8601String()),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(Icons.delete, color: Colors.white),
                    ),
                    confirmDismiss: (_) async {
                      return await _confirmDelete(context, entry);
                    },
                    child: Container(
                      margin: const EdgeInsets.symmetric(
                        vertical: 6,
                        horizontal: 4,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: theme.colorScheme.primary.withValues(alpha:
                              0.15,
                            ), // theme-based shadow
                            blurRadius: 10,
                            spreadRadius: 1,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        leading: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: trendColor.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(trendIcon, color: trendColor, size: 24),
                        ),
                        title: Text(
                          '${entry.weight.toStringAsFixed(1)} kg',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${entry.date.day}/${entry.date.month}/${entry.date.year}',
                              style: TextStyle(
                                color: theme.colorScheme.onSurface.withValues(alpha:
                                  0.8,
                                ),
                              ),
                            ),
                            if (entry.note != null && entry.note!.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(
                                  '📝 ${entry.note}',
                                  style: TextStyle(
                                    color: theme.colorScheme.onSurface
                                        .withValues(alpha: 0.7),
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        onTap: () => _editNoteDialog(context, entry),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 8),
              if (sortedList.length > 5)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => setState(() => showAll = !showAll),
                    child: Text(showAll ? 'Show Less' : 'Show More'),
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }

  Widget _summaryItem(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 6),
        Text(
          title,
          style: theme.textTheme.bodySmall!.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.titleMedium!.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Future<bool?> _confirmDelete(BuildContext context, WeightEntry entry) async {
    return await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Weight Entry"),
        content: const Text("Are you sure you want to delete this record?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              controller.weightList.remove(entry);
              await controller.saveWeights();
              if (context.mounted) {
                Navigator.pop(context, true);
              }
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }

  void _showSetGoalDialog(BuildContext context) {
    final goalController = TextEditingController(
      text: controller.goalWeight.value?.toStringAsFixed(1) ?? '',
    );
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Set Goal Weight'),
        content: TextField(
          controller: goalController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Goal Weight (kg)',
            hintText: 'e.g. 75.0',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final goalText = goalController.text.trim();
              if (goalText.isEmpty) {
                 ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Please enter a weight")),
                );
                return;
              }
              final goal = double.tryParse(goalText);
              if (goal != null && goal > 0 && goal < 500) {
                await controller.setGoal(goal);
                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Please enter a valid weight (0-500 kg)")),
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _editNoteDialog(BuildContext context, WeightEntry entry) {
    final noteController = TextEditingController(text: entry.note ?? '');
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit Note'),
        content: TextField(
          controller: noteController,
          decoration: const InputDecoration(labelText: 'Note'),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              entry.note = noteController.text;
              await controller.saveWeights();
              if (context.mounted) {
                Navigator.pop(context);
              }
              setState(() {});
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
