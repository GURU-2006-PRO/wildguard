import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class RiskPredictionView extends ConsumerWidget {
  const RiskPredictionView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            color: AppColors.wildlifeOrange.withOpacity(0.1),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.warning_amber, size: 48, color: AppColors.wildlifeOrange),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Current Risk Level', style: AppTextStyles.subtitle2),
                        const SizedBox(height: 4),
                        Text('MEDIUM', style: AppTextStyles.h4.copyWith(
                          color: AppColors.wildlifeOrange,
                        )),
                        const SizedBox(height: 4),
                        Text(
                          'Increased wildlife activity in your area',
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text('Safety Recommendations', style: AppTextStyles.h6),
          const SizedBox(height: 12),
          _buildRecommendationCard(
            'Avoid traveling alone',
            'Travel in groups, especially during dawn and dusk',
            Icons.group,
            AppColors.forestGreen,
          ),
          _buildRecommendationCard(
            'Stay on main roads',
            'Avoid shortcuts through dense forest areas',
            Icons.route,
            AppColors.skyBlue,
          ),
          _buildRecommendationCard(
            'Keep emergency contacts ready',
            'Ensure your phone is charged and contacts updated',
            Icons.phone,
            AppColors.wildlifeOrange,
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendationCard(String title, String description, IconData icon, Color color) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: AppTextStyles.subtitle2),
        subtitle: Text(description, style: AppTextStyles.body2),
      ),
    );
  }
}
