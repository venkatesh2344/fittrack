import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:fittrack/modules/home/weight_controller.dart';
import 'package:fittrack/modules/home/weight_entry.dart';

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
        title: const Text('FitTrack'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(widget.isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: widget.onToggleTheme,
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
                  color: theme.colorScheme.primary.withOpacity(0.5),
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
                    color: theme.colorScheme.onBackground.withOpacity(0.6),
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
        final goalLeft = goal != null ? (latest.weight - goal) : null;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ---------- Summary ----------
              Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _summaryItem(
                        context,
                        title: "Current",
                        value: "${latest.weight.toStringAsFixed(1)} kg",
                        icon: Icons.monitor_weight_outlined,
                        color: theme.colorScheme.primary,
                      ),
                      _summaryItem(
                        context,
                        title: "Change",
                        value:
                            "${change >= 0 ? '+' : ''}${change.toStringAsFixed(1)} kg",
                        icon: change >= 0
                            ? Icons.trending_up
                            : Icons.trending_down,
                        color: change >= 0 ? Colors.red : Colors.green,
                      ),
                      _summaryItem(
                        context,
                        title: "Last Updated",
                        value:
                            "${latest.date.day}/${latest.date.month}/${latest.date.year}",
                        icon: Icons.access_time,
                        color: theme.colorScheme.secondary,
                      ),
                    ],
                  ),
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
                        ? "Goal: ${goal!.toStringAsFixed(1)} kg"
                        : "No goal set",
                    style: theme.textTheme.titleMedium,
                  ),
                  subtitle: goal != null
                      ? Builder(
                          builder: (_) {
                            final double latestWeight =
                                latest.weight; // non-null
                            final double goalWeight =
                                goal!; // force non-null since we checked above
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

              // ---------- Chart ----------
              Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: SizedBox(
                    height: size.height * 0.3,
                    child: SfCartesianChart(
                      title: ChartTitle(
                        text: 'Weight Progress',
                        textStyle: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      tooltipBehavior: TooltipBehavior(enable: true),
                      primaryXAxis: CategoryAxis(labelRotation: 45),
                      primaryYAxis: NumericAxis(),
                      series: <CartesianSeries>[
                        AreaSeries<WeightEntry, String>(
                          dataSource: sortedList.reversed.toList(),
                          xValueMapper: (e, _) =>
                              '${e.date.day}/${e.date.month}',
                          yValueMapper: (e, _) => e.weight,
                          borderWidth: 2,
                          borderColor: theme.colorScheme.primary,
                          color: theme.colorScheme.primary.withOpacity(0.25),
                          markerSettings: const MarkerSettings(isVisible: true),
                          enableTooltip: true,
                          name: 'Weight',
                          // 👇 Custom tooltip text (always shows actual weight and date)
                          dataLabelSettings: const DataLabelSettings(
                            isVisible: false,
                          ),
                          pointColorMapper: (e, _) => theme.colorScheme.primary,
                          // 👇 add this
                          onPointTap: (ChartPointDetails details) {
                            final tapped = sortedList.reversed
                                .toList()[details.pointIndex!];
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  "📅 ${tapped.date.day}/${tapped.date.month}/${tapped.date.year} — ${tapped.weight.toStringAsFixed(1)} kg",
                                ),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          },
                        ),

                        if (goal != null)
                          LineSeries<WeightEntry, String>(
                            dataSource: sortedList
                                .map(
                                  (e) =>
                                      WeightEntry(date: e.date, weight: goal!),
                                )
                                .toList(),
                            xValueMapper: (e, _) =>
                                '${e.date.day}/${e.date.month}',
                            yValueMapper: (e, _) => e.weight,
                            color: goal! < latest.weight
                                ? Colors.red
                                : Colors.blue,
                            dashArray: const [5, 5],
                            width: 2,
                            name: goal! < latest.weight
                                ? 'Goal (Loss)'
                                : 'Goal (Gain)',
                            enableTooltip:
                                false, // 👈 Disable tooltip for goal line
                          ),
                      ],
                    ),
                  ),
                ),
              ),

              // ---------- Logs ----------
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recent Entries',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${sortedList.length} logs',
                    style: theme.textTheme.bodySmall!.copyWith(
                      color: theme.colorScheme.onBackground.withOpacity(0.6),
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
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.delete, color: Colors.white),
                    ),
                    confirmDismiss: (_) async {
                      return await _confirmDelete(context, entry);
                    },
                    child: Card(
                      elevation: 2,
                      margin: const EdgeInsets.symmetric(vertical: 5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        leading: Icon(trendIcon, color: trendColor),
                        title: Text('${entry.weight} kg'),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${entry.date.day}/${entry.date.month}/${entry.date.year}',
                            ),
                            if (entry.note != null && entry.note!.isNotEmpty)
                              Text(
                                '📝 ${entry.note}',
                                style: TextStyle(
                                  color: theme.colorScheme.onBackground
                                      .withOpacity(0.7),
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
            color: theme.colorScheme.onBackground.withOpacity(0.7),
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
              Navigator.pop(context, true);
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
      builder: (_) => AlertDialog(
        title: const Text('Set Goal Weight'),
        content: TextField(
          controller: goalController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Goal (kg)'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final goal = double.tryParse(goalController.text);
              if (goal != null) {
                await controller.setGoal(goal);
                Navigator.pop(context);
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
              Navigator.pop(context);
              setState(() {});
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
