import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class SOSManagementView extends ConsumerWidget {
  const SOSManagementView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.emergency, size: 64, color: AppColors.alertRed),
          const SizedBox(height: 16),
          Text('SOS Management', style: AppTextStyles.h5),
          const SizedBox(height: 8),
          Text(
            'Emergency response system',
            style: AppTextStyles.body2.copyWith(color: AppColors.grey600),
          ),
        ],
      ),
    );
  }
}
