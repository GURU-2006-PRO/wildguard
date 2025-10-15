import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/services/notification_service.dart';

class SOSButton extends ConsumerWidget {
  final VoidCallback onPressed;

  const SOSButton({
    super.key,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialButton(
      onPressed: onPressed,
      color: AppColors.error,
      padding: const EdgeInsets.all(16),
      shape: const CircleBorder(),
      child: const Icon(
        Icons.sos,
        color: Colors.white,
        size: 32,
      ),
    );
  }
}