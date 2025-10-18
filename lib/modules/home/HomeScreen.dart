import 'package:fittrack/modules/bmi_calorie/BmiCalorieTabScreen.dart';
import 'package:fittrack/modules/home/weight_controller.dart';
import 'package:fittrack/modules/home/weight_entry.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback onToggleTheme;
  final bool isDarkMode;

  HomeScreen({
    super.key,
    required this.onToggleTheme,
    required this.isDarkMode,
  });

  final WeightController controller = Get.put(WeightController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('FitTrack'),
        actions: [
          IconButton(
            icon: Icon(isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: onToggleTheme,
          ),
        ],
      ),

      // ---------------- BODY ----------------
      body: Obx(() {
        if (controller.weightList.isEmpty) {
          return const Center(
            child: Text('No weights logged yet. Tap + to add.'),
          );
        }

        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Weight trend chart
              SizedBox(
                height: 250,
                child: SfCartesianChart(
                  title: ChartTitle(
                    text: 'Weight Progress',
                    textStyle: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  tooltipBehavior: TooltipBehavior(
                    enable: true,
                    header: '',
                    format: 'Weight: point.y kg\nDate: point.x',
                    color: Theme.of(context)
                        .colorScheme
                        .secondary
                        .withOpacity(0.9),
                    textStyle: TextStyle(
                      color: Theme.of(context).colorScheme.onBackground,
                    ),
                  ),
                  plotAreaBorderWidth: 0,
                  primaryXAxis: CategoryAxis(
                    labelRotation: 45,
                    axisLine: const AxisLine(width: 0),
                    majorTickLines: const MajorTickLines(width: 0),
                    majorGridLines: MajorGridLines(
                      color: Theme.of(context)
                          .colorScheme
                          .onBackground
                          .withOpacity(0.05),
                    ),
                    labelStyle: TextStyle(
                      color: Theme.of(context).colorScheme.onBackground,
                    ),
                  ),
                  primaryYAxis: NumericAxis(
                    axisLine: const AxisLine(width: 0),
                    majorTickLines: const MajorTickLines(width: 0),
                    majorGridLines: MajorGridLines(
                      color: Theme.of(context)
                          .colorScheme
                          .onBackground
                          .withOpacity(0.05),
                    ),
                    labelStyle: TextStyle(
                      color: Theme.of(context).colorScheme.onBackground,
                    ),
                  ),
                  series: <CartesianSeries<WeightEntry, String>>[
                    LineSeries<WeightEntry, String>(
                      dataSource: controller.weightList,
                      xValueMapper: (WeightEntry entry, _) =>
                          '${entry.date.day}/${entry.date.month}',
                      yValueMapper: (WeightEntry entry, _) => entry.weight,
                      color: Theme.of(context).colorScheme.primary,
                      width: 3,
                      markerSettings: MarkerSettings(
                        isVisible: true,
                        color: Theme.of(context).colorScheme.secondary,
                        borderColor: Theme.of(context).colorScheme.primary,
                        borderWidth: 2,
                      ),
                      enableTooltip: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // List of weights
              Expanded(
                child: ListView.builder(
                  itemCount: controller.weightList.length,
                  itemBuilder: (context, index) {
                    final entry = controller.weightList[index];
                    return Card(
                      elevation: 2,
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        leading: const Icon(Icons.monitor_weight_outlined),
                        title: Text('${entry.weight} kg'),
                        subtitle: Text(
                          '${entry.date.day}/${entry.date.month}/${entry.date.year}',
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      }),

      // ---------------- FAB + BOTTOM BAR ----------------
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddWeightDialog(context),
        icon: const Icon(Icons.add),
        label: const Text("Add Weight"),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        color: Theme.of(context).colorScheme.surface,
        elevation: 8,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40.0, vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.show_chart_rounded),
                tooltip: 'Progress',
                onPressed: () {},
              ),
              IconButton(
                icon: const Icon(Icons.favorite_rounded),
                tooltip: 'BMI / Calorie',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const BmiCalorieTabScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------- DIALOG FOR ADD WEIGHT ----------------
  void _showAddWeightDialog(BuildContext context) {
    final TextEditingController weightController = TextEditingController();
    DateTime selectedDate = DateTime.now();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 20,
          right: 20,
          top: 24,
        ),
        child: StatefulBuilder(
          builder: (context, setState) {
            return Wrap(
              children: [
                Center(
                  child: Container(
                    height: 4,
                    width: 40,
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Colors.grey[400],
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                Text(
                  'Add Weight',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: weightController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Weight (kg)',
                    prefixIcon: Icon(Icons.monitor_weight_outlined),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Date: ${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) {
                          setState(() {
                            selectedDate = picked;
                          });
                        }
                      },
                      child: const Text('Select Date'),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () {
                    final weight = double.tryParse(weightController.text);
                    if (weight != null) {
                      controller.addWeightWithDate(weight, selectedDate);
                      Navigator.pop(context);
                    }
                  },
                  icon: const Icon(Icons.save),
                  label: const Text('Save Weight'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            );
          },
        ),
      ),
    );
  }
}
