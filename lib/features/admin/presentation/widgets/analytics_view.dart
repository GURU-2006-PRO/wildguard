import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class AnalyticsView extends ConsumerWidget {
  const AnalyticsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Wildlife Activity Analytics', style: AppTextStyles.h5),
          const SizedBox(height: 16),
          
          // Summary Cards
          Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  'Total Alerts',
                  '247',
                  Icons.notifications_active,
                  AppColors.wildlifeOrange,
                  '+12% this week',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSummaryCard(
                  'Active Cameras',
                  '42',
                  Icons.videocam,
                  AppColors.forestGreen,
                  '95% uptime',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  'SOS Requests',
                  '8',
                  Icons.emergency,
                  AppColors.alertRed,
                  '6 resolved',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSummaryCard(
                  'Avg Response',
                  '12 min',
                  Icons.timer,
                  AppColors.skyBlue,
                  '-3 min improved',
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Species Distribution Chart
          Text('Species Distribution', style: AppTextStyles.h6),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                height: 200,
                child: PieChart(
                  PieChartData(
                    sections: _getSpeciesSections(),
                    centerSpaceRadius: 40,
                    sectionsSpace: 2,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Weekly Activity Chart
          Text('Weekly Activity Trend', style: AppTextStyles.h6),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                height: 200,
                child: LineChart(
                  LineChartData(
                    gridData: FlGridData(show: true),
                    titlesData: FlTitlesData(
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: true, reservedSize: 40),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                            if (value.toInt() >= 0 && value.toInt() < days.length) {
                              return Text(days[value.toInt()]);
                            }
                            return const Text('');
                          },
                        ),
                      ),
                      rightTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      topTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                    ),
                    borderData: FlBorderData(show: true),
                    lineBarsData: [
                      LineChartBarData(
                        spots: [
                          const FlSpot(0, 15),
                          const FlSpot(1, 22),
                          const FlSpot(2, 18),
                          const FlSpot(3, 28),
                          const FlSpot(4, 25),
                          const FlSpot(5, 32),
                          const FlSpot(6, 29),
                        ],
                        isCurved: true,
                        color: AppColors.forestGreen,
                        barWidth: 3,
                        dotData: FlDotData(show: true),
                        belowBarData: BarAreaData(
                          show: true,
                          color: AppColors.forestGreen.withOpacity(0.1),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Hotspot Heatmap
          Text('Risk Prediction Heatmap', style: AppTextStyles.h6),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Container(
                    height: 200,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.severityLow,
                          AppColors.severityMedium,
                          AppColors.severityHigh,
                          AppColors.severityCritical,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        'Heatmap Visualization\n(Requires Map Integration)',
                        style: AppTextStyles.body1.copyWith(color: AppColors.white),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildLegendItem('Low Risk', AppColors.severityLow),
                      _buildLegendItem('Medium', AppColors.severityMedium),
                      _buildLegendItem('High', AppColors.severityHigh),
                      _buildLegendItem('Critical', AppColors.severityCritical),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(
    String title,
    String value,
    IconData icon,
    Color color,
    String subtitle,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 24),
                const Spacer(),
                Text(
                  value,
                  style: AppTextStyles.h4.copyWith(color: color),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(title, style: AppTextStyles.body2),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: AppTextStyles.caption.copyWith(color: AppColors.grey600),
            ),
          ],
        ),
      ),
    );
  }

  List<PieChartSectionData> _getSpeciesSections() {
    return [
      PieChartSectionData(
        value: 35,
        title: 'Tiger\n35%',
        color: AppColors.wildlifeOrange,
        radius: 60,
        titleStyle: AppTextStyles.caption.copyWith(
          color: AppColors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
      PieChartSectionData(
        value: 25,
        title: 'Leopard\n25%',
        color: AppColors.earthBrown,
        radius: 60,
        titleStyle: AppTextStyles.caption.copyWith(
          color: AppColors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
      PieChartSectionData(
        value: 20,
        title: 'Bear\n20%',
        color: AppColors.forestGreen,
        radius: 60,
        titleStyle: AppTextStyles.caption.copyWith(
          color: AppColors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
      PieChartSectionData(
        value: 20,
        title: 'Other\n20%',
        color: AppColors.skyBlue,
        radius: 60,
        titleStyle: AppTextStyles.caption.copyWith(
          color: AppColors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    ];
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: AppTextStyles.caption),
      ],
    );
  }
}
