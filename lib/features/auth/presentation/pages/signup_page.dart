import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/constants/app_constants.dart';

class SignUpPage extends ConsumerWidget {
  const SignUpPage({super.key});

  void _handleRoleSelection(BuildContext context, String role) {
    if (role == AppConstants.roleAdmin) {
      Navigator.of(context).pushReplacementNamed('/admin-dashboard');
    } else {
      Navigator.of(context).pushReplacementNamed('/user-dashboard');
    }
  }

  Widget _buildRoleCard({
    required BuildContext context,
    required String title,
    required String description,
    required IconData icon,
    required String role,
  }) {
    return SizedBox(
      width: double.infinity,
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: AppColors.forestGreen.withOpacity(0.2),
            width: 1,
          ),
        ),
        child: InkWell(
          onTap: () => _handleRoleSelection(context, role),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Icon(
                  icon,
                  size: 64,
                  color: AppColors.forestGreen,
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  style: AppTextStyles.h5.copyWith(
                    color: AppColors.forestGreen,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  description,
                  style: AppTextStyles.body2.copyWith(
                    color: AppColors.grey600,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Choose Your Role'),
        backgroundColor: AppColors.forestGreen,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.forestGreen.withOpacity(0.1),
              AppColors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const SizedBox(height: 20),
                Image.asset(
                  'assets/images/tadoba_logo.png',
                  width: 120,
                  height: 120,
                  errorBuilder: (context, error, stackTrace) {
                    return Icon(
                      Icons.forest,
                      size: 120,
                      color: AppColors.forestGreen,
                    );
                  },
                ),
                const SizedBox(height: 32),
                Text(
                  'Welcome to Tadoba Forest Guardian',
                  style: AppTextStyles.h4,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  'Select your role to continue',
                  style: AppTextStyles.body1.copyWith(color: AppColors.grey600),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 48),
                _buildRoleCard(
                  context: context,
                  title: 'Local Resident',
                  description: 'Access wildlife alerts and safety features',
                  icon: Icons.home_outlined,
                  role: AppConstants.roleUser,
                ),
                const SizedBox(height: 20),
                _buildRoleCard(
                  context: context,
                  title: 'Forest Official',
                  description: 'Manage alerts and monitor forest activity',
                  icon: Icons.security_outlined,
                  role: AppConstants.roleAdmin,
                ),
                const SizedBox(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Already have an account? ',
                      style: AppTextStyles.body2,
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      child: Text(
                        'Sign In',
                        style: AppTextStyles.body2.copyWith(
                          color: AppColors.forestGreen,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }


}
