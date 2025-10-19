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

        // Sort newest → oldest
        final sortedList = controller.weightList.toList()
          ..sort((a, b) => b.date.compareTo(a.date));

        final displayList = showAll ? sortedList : sortedList.take(5).toList();

        final latest = sortedList.first;
        final prev = sortedList.length > 1 ? sortedList[1] : null;
        final change = prev != null ? latest.weight - prev.weight : 0;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              // ---------- Summary Card ----------
              Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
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

              // ---------- Chart ----------
              Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: SizedBox(
                    height: size.height * 0.28,
                    child: SfCartesianChart(
                      title: ChartTitle(
                        text: 'Weight Progress',
                        textStyle: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      tooltipBehavior: TooltipBehavior(enable: true),
                      primaryXAxis: CategoryAxis(
                        labelRotation: 45,
                        labelStyle: TextStyle(
                          color: theme.colorScheme.onBackground,
                        ),
                      ),
                      primaryYAxis: NumericAxis(
                        labelStyle: TextStyle(
                          color: theme.colorScheme.onBackground,
                        ),
                      ),
                      series: <CartesianSeries<WeightEntry, String>>[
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
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // ---------- List Header ----------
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

              // ---------- Scrollable List (max 5 unless expanded) ----------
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
                        subtitle: Text(
                          '${entry.date.day}/${entry.date.month}/${entry.date.year}',
                        ),
                      ),
                    ),
                  );
                },
              ),

              // ---------- Show more / less ----------
              if (sortedList.length > 5)
                TextButton(
                  onPressed: () => setState(() => showAll = !showAll),
                  child: Text(showAll ? 'Show Less' : 'Show More'),
                ),
            ],
          ),
        );
      }),
    );
  }

  // ---------- Summary Item ----------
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
            color: theme.colorScheme.onBackground,
          ),
        ),
      ],
    );
  }

  // ---------- Confirm Delete ----------
  Future<bool?> _confirmDelete(BuildContext context, WeightEntry entry) async {
    final theme = Theme.of(context);
    return await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Weight Entry"),
        content: const Text("Are you sure you want to delete this record?"),
        actions: [
          TextButton(
            child: Text(
              "Cancel",
              style: TextStyle(color: theme.colorScheme.primary),
            ),
            onPressed: () => Navigator.pop(context, false),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("Delete"),
            onPressed: () async {
              controller.weightList.remove(entry);
              await controller.saveWeights();
              Navigator.pop(context, true);
            },
          ),
        ],
      ),
    );
  }

  
}
