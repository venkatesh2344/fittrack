import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fitos/modules/home/weight_controller.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<WeightController>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        children: [
          _buildSectionTitle(context, 'Units & Measurements'),
          _buildCard(
            context,
            child: Column(
              children: [
                Obx(() => ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.monitor_weight_outlined, color: theme.colorScheme.primary),
                      ),
                      title: const Text('Weight Unit', style: TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('Current: ${controller.weightUnit.value.toUpperCase()}'),
                      trailing: SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(value: 'kg', label: Text('KG')),
                          ButtonSegment(value: 'lb', label: Text('LB')),
                        ],
                        selected: {controller.weightUnit.value},
                        onSelectionChanged: (val) => controller.updateWeightUnit(val.first),
                        showSelectedIcon: false,
                        style: const ButtonStyle(visualDensity: VisualDensity.compact),
                      ),
                    )),
                const Divider(indent: 70),
                Obx(() => ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.height, color: theme.colorScheme.primary),
                      ),
                      title: const Text('Height Unit', style: TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('Current: ${controller.heightUnit.value == 'cm' ? 'Centimeters' : 'Feet/Inches'}'),
                      trailing: SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(value: 'cm', label: Text('CM')),
                          ButtonSegment(value: 'ft', label: Text('FT')),
                        ],
                        selected: {controller.heightUnit.value},
                        onSelectionChanged: (val) => controller.updateHeightUnit(val.first),
                        showSelectedIcon: false,
                        style: const ButtonStyle(visualDensity: VisualDensity.compact),
                      ),
                    )),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _buildSectionTitle(context, 'Legal & Information'),
          _buildCard(
            context,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.description_outlined),
                  title: const Text('Privacy Policy'),
                  onTap: () => _showPrivacyPolicy(context),
                  trailing: const Icon(Icons.chevron_right),
                ),
                const Divider(indent: 50),
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('App Version'),
                  trailing: Text('1.0.0 (Build 1)', style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold)),
                ),
                const Divider(indent: 50),
                ListTile(
                  leading: const Icon(Icons.help_outline),
                  title: const Text('Support'),
                  subtitle: const Text('Contact us for help or feedback'),
                  onTap: () {
                    Get.snackbar('Support', 'Please email us at support@fitos.app', snackPosition: SnackPosition.BOTTOM);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _buildSectionTitle(context, 'Advanced'),
          _buildCard(
            context,
            child: ListTile(
              leading: const Icon(Icons.delete_forever_outlined, color: Colors.red),
              title: const Text('Reset All Data', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
              subtitle: const Text('Permanently delete all logs and goals'),
              onTap: () => _showResetConfirmation(context, controller),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(BuildContext context, {required Widget child}) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant.withOpacity(0.5)),
      ),
      child: child,
    );
  }

  void _showPrivacyPolicy(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Privacy Policy'),
        content: const SingleChildScrollView(
          child: Text(
            'Effective Date: May 13, 2026\n\n'
            '1. Data Collection\n'
            'Fitos is a privacy-first application. We do not collect, transmit, or sell any of your personal health data. All weight entries, goals, and metric calculations are stored strictly locally on your device.\n\n'
            '2. Data Usage\n'
            'The data you enter is used exclusively to generate progress charts, calculate BMI/Calorie metrics, and provide you with a history of your fitness journey.\n\n'
            '3. Third Parties\n'
            'We do not share any data with third-party services. There are no trackers or analytical scripts embedded in the app.\n\n'
            '4. Your Control\n'
            'You have full control over your data. You can view, modify, or delete your entries at any time using the "Reset All Data" option in Settings.\n\n'
            'By using Fitos, you consent to this localized data processing approach.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('I Understand'),
          ),
        ],
      ),
    );
  }

  void _showResetConfirmation(BuildContext context, WeightController controller) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Everything?'),
        content: const Text('This will permanently delete all your weight history and goals. This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              await controller.resetAllData();
              Navigator.pop(context);
              Get.snackbar('Success', 'All data has been cleared.', snackPosition: SnackPosition.BOTTOM);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: const Text('Reset Data'),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 12),
      child: Text(
        title.toUpperCase(),
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.2,
            ),
      ),
    );
  }
}
