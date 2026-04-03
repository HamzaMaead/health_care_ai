import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/main_app_bar.dart';
import '../../../../core/widgets/medical_card.dart';

/// ── STEP 2 OF 3: Duration Selection ─────────────────────────────────────────
///
/// Receives: selectedModules: List<String>
/// Passes to ShareGenerationScreen: selectedModules + expiresAt: DateTime
class ShareDurationScreen extends StatefulWidget {
  final List<String> selectedModules;
  const ShareDurationScreen({super.key, required this.selectedModules});

  @override
  State<ShareDurationScreen> createState() => _ShareDurationScreenState();
}

class _ShareDurationScreenState extends State<ShareDurationScreen> {
  int _selectedPresetIndex = 1; // Default = 24 hours
  bool _isCustomDuration = false;
  final TextEditingController _customValueController =
      TextEditingController(text: '1');
  String _customUnit = 'أيام';

  final List<Map<String, dynamic>> _presets = [
    {'label': '1 ساعة', 'duration': const Duration(hours: 1)},
    {'label': '24 ساعة', 'duration': const Duration(hours: 24)},
    {'label': '7 أيام', 'duration': const Duration(days: 7)},
    {'label': '30 يوماً', 'duration': const Duration(days: 30)},
  ];

  DateTime get _calculatedExpiresAt {
    final now = DateTime.now();
    if (!_isCustomDuration) {
      return now.add(_presets[_selectedPresetIndex]['duration'] as Duration);
    }
    final val = int.tryParse(_customValueController.text) ?? 1;
    switch (_customUnit) {
      case 'دقائق':
        return now.add(Duration(minutes: val));
      case 'ساعات':
        return now.add(Duration(hours: val));
      case 'أيام':
        return now.add(Duration(days: val));
      case 'أسابيع':
        return now.add(Duration(days: val * 7));
      default:
        return now.add(const Duration(days: 1));
    }
  }

  @override
  void dispose() {
    _customValueController.dispose();
    super.dispose();
  }

  void _proceed() {
    context.push('/share_generation', extra: {
      'selectedModules': widget.selectedModules,
      'expiresAt': _calculatedExpiresAt,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MainAppBar(
        title: 'مدة الوصول',
        hasNotification: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'تحديد مدة الصلاحية',
              style: Theme.of(context)
                  .textTheme
                  .displayLarge
                  ?.copyWith(fontSize: 20),
            ),
            const SizedBox(height: 8),
            Text(
              'اختر المدة التي سيظل فيها الطبيب قادراً على الوصول لبياناتك. '
              'بعد انتهاء هذه المدة يُحجب الوصول تلقائياً ولا تحتاج لأي إجراء منك.',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: Colors.grey.shade700),
            ),
            const SizedBox(height: 24),

            // ── Preset Durations ────────────────────────────────────────────
            Text(
              'المدد المقترحة:',
              style: Theme.of(context)
                  .textTheme
                  .bodyLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 2.5,
              children: List.generate(_presets.length, (index) {
                final isSelected =
                    !_isCustomDuration && _selectedPresetIndex == index;
                return InkWell(
                  onTap: () {
                    setState(() {
                      _isCustomDuration = false;
                      _selectedPresetIndex = index;
                    });
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected ? AppTheme.azureBlue : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? AppTheme.azureBlue
                            : Colors.grey.shade300,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      _presets[index]['label'] as String,
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.black87,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 20),

            // ── Custom Duration ─────────────────────────────────────────────
            InkWell(
              onTap: () => setState(() => _isCustomDuration = true),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _isCustomDuration
                      ? AppTheme.azureBlue.withValues(alpha: 0.05)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _isCustomDuration
                        ? AppTheme.azureBlue
                        : Colors.grey.shade300,
                    width: _isCustomDuration ? 2 : 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          _isCustomDuration
                              ? Icons.radio_button_checked
                              : Icons.radio_button_unchecked,
                          color: _isCustomDuration
                              ? AppTheme.azureBlue
                              : Colors.grey,
                        ),
                        const SizedBox(width: 8),
                        const Text('مدة مخصصة',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 15)),
                      ],
                    ),
                    if (_isCustomDuration) ...[
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: TextFormField(
                              controller: _customValueController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'القيمة',
                                border: OutlineInputBorder(),
                                contentPadding: EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 8),
                              ),
                              onChanged: (_) => setState(() {}),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            flex: 3,
                            child: DropdownButtonFormField<String>(
                              value: _customUnit,
                              decoration: const InputDecoration(
                                border: OutlineInputBorder(),
                                contentPadding: EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 8),
                              ),
                              items: ['دقائق', 'ساعات', 'أيام', 'أسابيع']
                                  .map((u) => DropdownMenuItem(
                                      value: u, child: Text(u)))
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() => _customUnit = val);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // ── Expiry Preview ──────────────────────────────────────────────
            MedicalCard(
              padding: const EdgeInsets.all(16),
              color: AppTheme.emeraldGreen.withValues(alpha: 0.08),
              child: Row(
                children: [
                  const Icon(Icons.info_outline,
                      color: AppTheme.emeraldGreen, size: 28),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'تاريخ انتهاء الصلاحية:',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.emeraldGreen),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _formatDate(_calculatedExpiresAt),
                          style: const TextStyle(fontSize: 15),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // ── Actions ─────────────────────────────────────────────────────
            Row(
              children: [
                Expanded(
                  flex: 1,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      foregroundColor: Colors.grey.shade700,
                    ),
                    onPressed: () => context.pop(),
                    child: const Text('رجوع'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.azureBlue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    onPressed: _proceed,
                    child: const Text('توليد رابط الموافقة',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.year}/${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')} '
        '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}
