import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/main_app_bar.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/measurements_provider.dart';

class LastMeasurementsScreen extends StatelessWidget {
  const LastMeasurementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MeasurementsProvider>();
    final bp = provider.latestBloodPressure;
    final sugar = provider.latestSugar;
    final weight = provider.latestWeight;
    final temp = provider.latestTemperature;

    return Scaffold(
      appBar: const MainAppBar(title: 'آخر القياسات', showSearch: false),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'أحدث القراءات المسجلة',
              style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 20),
            ),
            const SizedBox(height: 16),
            if (bp != null) ...[
              _buildMeasurementCard(
                context: context,
                title: 'ضغط الدم',
                value: bp.value,
                date: bp.timestamp.toString().substring(0, 16),
                icon: Icons.favorite,
                color: Colors.red,
                isAbnormal: bp.isAbnormal,
              ),
              const SizedBox(height: 12),
            ],
            if (sugar != null) ...[
              _buildMeasurementCard(
                context: context,
                title: 'نسبة السكر',
                value: sugar.value,
                date: sugar.timestamp.toString().substring(0, 16),
                icon: Icons.water_drop,
                color: AppTheme.azureBlue,
                isAbnormal: sugar.isAbnormal,
              ),
              const SizedBox(height: 12),
            ],
            if (weight != null) ...[
              _buildMeasurementCard(
                context: context,
                title: 'الوزن',
                value: weight.value,
                date: weight.timestamp.toString().substring(0, 16),
                icon: Icons.monitor_weight,
                color: Colors.orange,
                isAbnormal: weight.isAbnormal,
              ),
              const SizedBox(height: 12),
            ],
            if (temp != null) ...[
              _buildMeasurementCard(
                context: context,
                title: 'درجة الحرارة',
                value: temp.value,
                date: temp.timestamp.toString().substring(0, 16),
                icon: Icons.thermostat,
                color: AppTheme.subtitleColor,
                isAbnormal: temp.isAbnormal,
              ),
            ],
            if (bp == null && sugar == null && weight == null && temp == null)
               const Center(
                 child: Padding(
                   padding: EdgeInsets.only(top: 32.0),
                   child: Text('لا توجد قراءات مسجلة بعد'),
                 )
               ),
          ],
        ),
      ),
    );
  }

  Widget _buildMeasurementCard({
    required BuildContext context,
    required String title,
    required String value,
    required String date,
    required IconData icon,
    required Color color,
    required bool isAbnormal,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isAbnormal ? Colors.red.shade50 : color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: color,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 16),
                    ),
                    Text(
                      isAbnormal ? 'محذِّر' : 'طبيعي',
                      style: TextStyle(
                        color: isAbnormal ? Colors.red : AppTheme.emeraldGreen,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: isAbnormal ? Colors.red : Colors.black,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  date,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
