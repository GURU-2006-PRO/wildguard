import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../ai_assistant/presentation/pages/ai_assistant_page.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class LocalResidentDashboard extends ConsumerWidget {
  const LocalResidentDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final features = [
      _FeatureItem(
        title: 'Wildlife Alerts',
        icon: Icons.warning_amber_rounded,
        color: Colors.orange,
        onTap: () {
          // Navigate to Wildlife Alerts
        },
      ),
      _FeatureItem(
        title: 'Emergency Contacts',
        icon: Icons.emergency,
        color: Colors.red,
        onTap: () {
          // Navigate to Emergency Contacts
        },
      ),
      _FeatureItem(
        title: 'Safety Guidelines',
        icon: Icons.health_and_safety,
        color: Colors.green,
        onTap: () {
          // Navigate to Safety Guidelines
        },
      ),
      _FeatureItem(
        title: 'AI Assistant',
        icon: FontAwesomeIcons.robot,
        color: Colors.blue,
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const AiAssistantPage(),
            ),
          );
        },
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Local Resident Dashboard'),
      ),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(16.0),
        children: features.map((feature) {
          return Card(
            elevation: 4.0,
            child: InkWell(
              onTap: feature.onTap,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    feature.icon,
                    size: 48.0,
                    color: feature.color,
                  ),
                  const SizedBox(height: 16.0),
                  Text(
                    feature.title,
                    style: const TextStyle(
                      fontSize: 16.0,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _FeatureItem {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  _FeatureItem({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });
}