import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fitos/utils/preferences_helper.dart';

class SettingsController extends GetxController {
  var weightUnit = 'kg'.obs;
  var heightUnit = 'cm'.obs;

  @override
  void onInit() {
    super.onInit();
    loadSettings();
  }

  void loadSettings() async {
    weightUnit.value = await PreferencesHelper.getWeightUnit();
    heightUnit.value = await PreferencesHelper.getHeightUnit();
  }

  void updateWeightUnit(String unit) async {
    weightUnit.value = unit;
    await PreferencesHelper.saveWeightUnit(unit);
  }

  void updateHeightUnit(String unit) async {
    heightUnit.value = unit;
    await PreferencesHelper.saveHeightUnit(unit);
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SettingsController());
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionTitle(context, 'Preferences'),
          Obx(() => ListTile(
                leading: const Icon(Icons.monitor_weight_outlined),
                title: const Text('Weight Unit'),
                subtitle: Text('Current: ${controller.weightUnit.value}'),
                trailing: DropdownButton<String>(
                  value: controller.weightUnit.value,
                  items: ['kg', 'lb'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                  onChanged: (val) => controller.updateWeightUnit(val!),
                ),
              )),
          Obx(() => ListTile(
                leading: const Icon(Icons.height),
                title: const Text('Height Unit'),
                subtitle: Text('Current: ${controller.heightUnit.value}'),
                trailing: DropdownButton<String>(
                  value: controller.heightUnit.value,
                  items: ['cm', 'ft'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                  onChanged: (val) => controller.updateHeightUnit(val!),
                ),
              )),
          const Divider(),
          _buildSectionTitle(context, 'App Info'),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('Version'),
            trailing: Text('1.0.0'),
          ),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: const Text('Privacy Policy'),
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Privacy Policy'),
                  content: const SingleChildScrollView(
                    child: Text(
                      'Your privacy is important to us. Fitos: Weight Tracker & Fitness Tools collects and stores your weight data locally on your device using SharedPreferences. \n\n'
                      'We do not upload your data to any external servers. All calculations (BMI, Calorie) are performed locally on your device. \n\n'
                      'By using this app, you agree to the local storage of your data.',
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Close'),
                    ),
                  ],
                ),
              );
            },
          ),
          const Divider(),
          _buildSectionTitle(context, 'Data Management'),
          ListTile(
            leading: const Icon(Icons.file_download_outlined),
            title: const Text('Export Data (CSV)'),
            subtitle: const Text('Save your weight logs locally'),
            onTap: () {
              Get.snackbar('Coming Soon', 'CSV Export will be available in the next update!',
                  snackPosition: SnackPosition.BOTTOM);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: Text(
        title.toUpperCase(),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }
}
