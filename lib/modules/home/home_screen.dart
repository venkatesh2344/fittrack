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
  final WeightController controller = Get.find<WeightController>();
  bool showAll = false;

  double _convert(double kg) {
    if (controller.weightUnit.value == 'lb') {
      return kg * 2.20462;
    }
    return kg;
  }

  String _format(double kg, {int decimal = 1}) {
    final value = _convert(kg);
    return "${value.toStringAsFixed(decimal)} ${controller.weightUnit.value}";
  }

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
        
        final latestDisp = _convert(latest.weight);
        final prevDisp = prev != null ? _convert(prev.weight) : latestDisp;
        final changeDisp = latestDisp - prevDisp;

        final goal = controller.goalWeight.value;
        final goalDisp = goal != null ? _convert(goal) : null;

        final bool isGainGoal = goal != null ? goal > latest.weight : false;
        final bool isPositiveChange = changeDisp > 0;

        final changeIcon = isPositiveChange ? Icons.trending_up : Icons.trending_down;

        final changeColor = isGainGoal
            ? (isPositiveChange ? Colors.green : Colors.red)
            : (isPositiveChange ? Colors.red : Colors.green);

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
                padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 12),
                child: IntrinsicHeight(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _summaryItem(
                        context,
                        title: "Current",
                        value: _format(latest.weight),
                        icon: Icons.monitor_weight_rounded,
                        color: theme.colorScheme.primary,
                      ),
                      VerticalDivider(color: theme.colorScheme.outlineVariant, thickness: 1, indent: 10, endIndent: 10),
                      _summaryItem(
                        context,
                        title: "Change",
                        value: "${changeDisp >= 0 ? '+' : ''}${changeDisp.toStringAsFixed(1)} ${controller.weightUnit.value}",
                        icon: changeIcon,
                        color: changeColor,
                      ),
                      VerticalDivider(color: theme.colorScheme.outlineVariant, thickness: 1, indent: 10, endIndent: 10),
                      _summaryItem(
                        context,
                        title: "Updated",
                        value: "${latest.date.day} ${_getMonth(latest.date.month)}",
                        icon: Icons.history_rounded,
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
                  leading: const Icon(Icons.flag_rounded),
                  title: Text(
                    goalDisp != null
                        ? "Goal: ${goalDisp.toStringAsFixed(1)} ${controller.weightUnit.value}"
                        : "No goal set",
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  subtitle: goalDisp != null
                      ? Builder(
                          builder: (_) {
                            final remaining = (goalDisp - latestDisp).abs();
                            final bool isGoalAchieved = isGainGoal
                                ? latestDisp >= goalDisp
                                : latestDisp <= goalDisp;

                            if (isGoalAchieved) {
                              return const Text(
                                "🎯 Goal achieved!",
                                style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                              );
                            } else {
                              return Text(
                                "${remaining.toStringAsFixed(1)} ${controller.weightUnit.value} to ${isGainGoal ? 'gain' : 'lose'}",
                                style: TextStyle(
                                  color: isGainGoal ? Colors.blueAccent : Colors.redAccent,
                                  fontWeight: FontWeight.w500,
                                ),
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

              // ---------- Progress Chart ----------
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
                        text: 'Progress Tracker (${controller.weightUnit.value})',
                        textStyle: TextStyle(
                          fontWeight: FontWeight.w900,
                          color: theme.brightness == Brightness.dark ? Colors.white : Colors.black87,
                          fontSize: 16,
                        ),
                      ),
                      tooltipBehavior: TooltipBehavior(
                        enable: true,
                        color: Colors.transparent,
                        builder: (dynamic data, dynamic point, dynamic series, int pointIndex, int seriesIndex) {
                          final entry = data as WeightEntry;
                          return Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surface,
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10)],
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('${entry.date.day}/${entry.date.month}/${entry.date.year}',
                                    style: const TextStyle(fontWeight: FontWeight.bold)),
                                Text(_format(entry.weight),
                                    style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          );
                        },
                      ),
                      primaryXAxis: CategoryAxis(
                        labelRotation: 45,
                        majorGridLines: const MajorGridLines(width: 0),
                      ),
                      primaryYAxis: NumericAxis(
                        majorGridLines: MajorGridLines(width: 0.3, color: theme.colorScheme.onSurface.withOpacity(0.1)),
                      ),
                      series: <CartesianSeries>[
                        AreaSeries<WeightEntry, String>(
                          dataSource: sortedList.reversed.toList(),
                          xValueMapper: (e, _) => '${e.date.day}/${e.date.month}',
                          yValueMapper: (e, _) => _convert(e.weight),
                          borderWidth: 3,
                          borderColor: theme.colorScheme.primary,
                          gradient: LinearGradient(
                            colors: [theme.colorScheme.primary.withOpacity(0.3), Colors.transparent],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                          markerSettings: const MarkerSettings(isVisible: true),
                        ),
                        if (goal != null)
                          LineSeries<WeightEntry, String>(
                            dataSource: sortedList.map((e) => WeightEntry(date: e.date, weight: goal)).toList(),
                            xValueMapper: (e, _) => '${e.date.day}/${e.date.month}',
                            yValueMapper: (e, _) => _convert(e.weight),
                            color: isGainGoal ? Colors.green : Colors.red,
                            dashArray: const [8, 4],
                            width: 2,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // ---------- Logs ----------
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Recent Entries', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                  Text('${sortedList.length} logs', style: theme.textTheme.bodySmall),
                ],
              ),
              const SizedBox(height: 12),
              ListView.builder(
                itemCount: displayList.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemBuilder: (context, index) {
                  final entry = displayList[index];
                  final weightDisp = _convert(entry.weight);
                  
                  final prevWeight = index < sortedList.length - 1 ? sortedList[index + 1].weight : entry.weight;
                  final diff = entry.weight - prevWeight;

                  return Dismissible(
                    key: ValueKey(entry.date.toIso8601String()),
                    direction: DismissDirection.endToStart,
                    onDismissed: (_) => controller.weightList.remove(entry),
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      color: Colors.red,
                      child: const Icon(Icons.delete, color: Colors.white),
                    ),
                    child: Card(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: diff == 0 ? Colors.grey.withOpacity(0.1) : (diff > 0 ? Colors.red.withOpacity(0.1) : Colors.green.withOpacity(0.1)),
                          child: Icon(
                            diff == 0 ? Icons.remove : (diff > 0 ? Icons.trending_up : Icons.trending_down),
                            color: diff == 0 ? Colors.grey : (diff > 0 ? Colors.red : Colors.green),
                          ),
                        ),
                        title: Text(
                          "${weightDisp.toStringAsFixed(1)} ${controller.weightUnit.value}",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text('${entry.date.day}/${entry.date.month}/${entry.date.year}'),
                        trailing: entry.note != null && entry.note!.isNotEmpty ? const Icon(Icons.note_alt_outlined, size: 18) : null,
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

  Widget _summaryItem(BuildContext context, {required String title, required String value, required IconData icon, required Color color}) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 6),
        Text(title, style: theme.textTheme.bodySmall),
        const SizedBox(height: 4),
        Text(value, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
      ],
    );
  }

  void _showSetGoalDialog(BuildContext context) {
    final goalDisp = controller.goalWeight.value != null ? _convert(controller.goalWeight.value!) : null;
    final goalController = TextEditingController(text: goalDisp?.toStringAsFixed(1) ?? '');
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Set Goal Weight (${controller.weightUnit.value})'),
        content: TextField(
          controller: goalController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          autofocus: true,
          decoration: InputDecoration(hintText: 'e.g. ${controller.weightUnit.value == 'kg' ? '75.0' : '165.0'}'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final val = double.tryParse(goalController.text);
              if (val != null) {
                double kg = val;
                if (controller.weightUnit.value == 'lb') kg = kg * 0.453592;
                controller.setGoal(kg);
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
        content: TextField(controller: noteController, decoration: const InputDecoration(labelText: 'Note'), maxLines: 3),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              entry.note = noteController.text;
              controller.saveWeights();
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
  String _getMonth(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[month - 1];
  }
}
