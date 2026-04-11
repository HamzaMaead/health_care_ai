import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/utils/input_validators.dart';
import 'package:provider/provider.dart';
import 'dart:math';
import '../../../../core/providers/measurements_provider.dart';
import '../../../../core/providers/profile_provider.dart';
import '../../../../core/providers/auth_provider.dart';
import 'package:health_care_ai/features/models/biometric_reading_model.dart';
import 'package:health_care_ai/features/analytics/services/gemini_analytics_service.dart';

import '../../../../core/providers/audit_log_provider.dart';

class AddReadingScreen extends StatefulWidget {
  final bool isEditing;
  final BiometricReadingModel? initialData;

  const AddReadingScreen({super.key, this.isEditing = false, this.initialData});

  @override
  State<AddReadingScreen> createState() => _AddReadingScreenState();
}

class _AddReadingScreenState extends State<AddReadingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  String _selectedMeasurement = 'blood_pressure';
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  String? _selectedMealContext;
  String? _selectedMeasurementMethod;
  final Map<String, String> _formValues = {};

  @override
  void initState() {
    super.initState();
    if (widget.isEditing && widget.initialData != null) {
      final data = widget.initialData!;
      _notesController.text = data.notes ?? '';

      // Select the correct measurement type
      if (data.type == 'ضغط الدم') {
        _selectedMeasurement = 'blood_pressure';
      } else if (data.type == 'السكر') {
        _selectedMeasurement = 'glucose';
      } else if (data.type == 'درجة الحرارة') {
        _selectedMeasurement = 'temperature';
      } else if (data.type == 'الوزن') {
        _selectedMeasurement = 'weight';
      }

      // Pre-fill specifics if they exist
      if (data.mealContext != null) {
        _selectedMealContext = data.mealContext;
      }
      if (data.measurementMethod != null) {
        _selectedMeasurementMethod = data.measurementMethod;
      }

      _selectedDate = data.timestamp;
      _selectedTime = TimeOfDay.fromDateTime(data.timestamp);
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  bool _calculateIsAbnormal(String type, String value) {
    try {
      if (type == 'ضغط الدم') {
        final parts = value.split(' / ');
        if (parts.length == 2) {
          final sys = double.tryParse(parts[0]) ?? 0;
          final dia = double.tryParse(parts[1].split(' ')[0]) ?? 0;
          return sys > 140 || dia > 90 || sys < 90 || dia < 60;
        }
      } else if (type == 'السكر') {
        final val = double.tryParse(value.split(' ')[0]) ?? 0;
        if (_selectedMealContext == 'صائم') {
          return val > 126 || val < 70;
        }
        return val > 200 || val < 70;
      } else if (type == 'درجة الحرارة') {
        final val = double.tryParse(value.split(' ')[0]) ?? 0;
        return val > 38.0 || val < 36.0;
      } else if (type == 'الوزن') {
        return false;
      }
    } catch (_) {}
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          widget.isEditing ? 'تعديل السجل' : 'إضافة قراءة',
          style: const TextStyle(color: Colors.black),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_forward, color: Colors.black),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Profile Selector Header
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.azureBlue.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.azureBlue.withValues(alpha: 0.2),
                  ),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: Colors.white,
                      child: Icon(Icons.person, color: AppTheme.azureBlue),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'إضافة قراءة لـ:',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Consumer2<ProfileProvider, AuthProvider>(
                        builder: (context, profileProvider, authProvider, child) {
                          final profile = profileProvider.currentProfile;
                          final accountName =
                              authProvider.currentUser?.name ?? 'مستخدم';
                          final profileName = profile?.name ?? 'مستخدم';

                          final displayName = profile?.isMain == true
                              ? accountName
                              : profileName;
                          final rel = profile?.relationship == 'شخصي'
                              ? ''
                              : (profile?.relationship ?? '');

                          return Text(
                            '$rel ($displayName)',
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(fontWeight: FontWeight.bold),
                            overflow: TextOverflow.ellipsis,
                          );
                        },
                      ),
                    ),
                    const Icon(Icons.swap_horiz, color: AppTheme.azureBlue),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Measurement Type Selector
              Text(
                'نوع القياس',
                style: Theme.of(
                  context,
                ).textTheme.displayLarge?.copyWith(fontSize: 18),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 100,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _buildMeasurementType(
                      'ضغط الدم',
                      Icons.favorite,
                      'blood_pressure',
                      Colors.red,
                    ),
                    const SizedBox(width: 12),
                    _buildMeasurementType(
                      'سكر الدم',
                      Icons.water_drop,
                      'glucose',
                      AppTheme.azureBlue,
                    ),
                    const SizedBox(width: 12),
                    _buildMeasurementType(
                      'درجة الحرارة',
                      Icons.thermostat,
                      'temperature',
                      Colors.orange,
                    ),
                    const SizedBox(width: 12),
                    _buildMeasurementType(
                      'الوزن',
                      Icons.scale,
                      'weight',
                      Colors.green,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Value Input Fields (Dynamic based on type)
              Text(
                'القيمة',
                style: Theme.of(
                  context,
                ).textTheme.displayLarge?.copyWith(fontSize: 18),
              ),
              const SizedBox(height: 12),
              if (_selectedMeasurement == 'blood_pressure') ...[
                Row(
                  children: [
                    Expanded(
                      child: _buildInputField(
                        'الانقباضي (SYS)',
                        min: 70,
                        max: 250,
                        initialValue:
                            widget.isEditing && widget.initialData != null
                            ? widget.initialData!.value.split(' / ')[0]
                            : null,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildInputField(
                        'الانبساطي (DIA)',
                        min: 40,
                        max: 150,
                        initialValue:
                            widget.isEditing && widget.initialData != null
                            ? widget.initialData!.value
                                  .split(' / ')[1]
                                  .split(' ')[0]
                            : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildInputField(
                  'النبض (Pulse)',
                  min: 30,
                  max: 200,
                  initialValue:
                      widget.isEditing && widget.initialData?.pulse != null
                      ? widget.initialData!.pulse!.replaceAll(' bpm', '')
                      : null,
                ),
              ] else if (_selectedMeasurement == 'glucose') ...[
                _buildInputField(
                  'القيمة (${_getUnit()})',
                  min: 20,
                  max: 600,
                  initialValue: widget.isEditing && widget.initialData != null
                      ? widget.initialData!.value.replaceAll(' mg/dL', '')
                      : null,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _selectedMealContext,
                  decoration: InputDecoration(
                    labelText: 'حالة الوجبة',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                  ),
                  items:
                      [
                            'صائم',
                            'قبل الإفطار',
                            'بعد الإفطار',
                            'قبل الغداء',
                            'بعد الغداء',
                            'قبل العشاء',
                            'بعد العشاء',
                            'عشوائي',
                          ]
                          .map(
                            (e) => DropdownMenuItem(value: e, child: Text(e)),
                          )
                          .toList(),
                  onChanged: (val) =>
                      setState(() => _selectedMealContext = val),
                ),
              ] else if (_selectedMeasurement == 'temperature') ...[
                _buildInputField(
                  'القيمة (${_getUnit()})',
                  min: 30,
                  max: 45,
                  initialValue: widget.isEditing && widget.initialData != null
                      ? widget.initialData!.value.replaceAll(' °C', '')
                      : null,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _selectedMeasurementMethod,
                  decoration: InputDecoration(
                    labelText: 'طريقة القياس (اختياري)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                  ),
                  items: ['فموي', 'تحت الإبط', 'الأذن', 'الجبهة']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (val) =>
                      setState(() => _selectedMeasurementMethod = val),
                ),
              ] else if (_selectedMeasurement == 'weight') ...[
                _buildInputField(
                  'القيمة (${_getUnit()})',
                  min: 2,
                  max: 300,
                  initialValue: widget.isEditing && widget.initialData != null
                      ? widget.initialData!.value.replaceAll(' kg', '')
                      : null,
                ),
              ] else ...[
                _buildInputField(
                  'القيمة (${_getUnit()})',
                  initialValue: widget.isEditing && widget.initialData != null
                      ? widget.initialData!.value
                      : null,
                ),
              ],
              const SizedBox(height: 24),

              // Date & Time Picker
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'التاريخ',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 8),
                        InkWell(
                          onTap: () async {
                            final date = await showDatePicker(
                              context: context,
                              initialDate: _selectedDate,
                              firstDate: DateTime(2020),
                              lastDate: DateTime.now(),
                            );
                            if (date != null) {
                              setState(() => _selectedDate = date);
                            }
                          },
                          child: _buildPickerContainer(
                            "${_selectedDate.year}-${_selectedDate.month}-${_selectedDate.day}",
                            Icons.calendar_today,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'الوقت',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 8),
                        InkWell(
                          onTap: () async {
                            final time = await showTimePicker(
                              context: context,
                              initialTime: _selectedTime,
                            );
                            if (time != null) {
                              setState(() => _selectedTime = time);
                            }
                          },
                          child: _buildPickerContainer(
                            _selectedTime.format(context),
                            Icons.access_time,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Optional Notes
              Text(
                'ملاحظات (اختياري)',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _notesController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'مثال: صائم، بعد الدواء...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.all(16),
                ),
              ),
              const SizedBox(height: 48),

              // Save Button
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    _formKey.currentState!.save();
                    _saveMeasurement(context);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.azureBlue,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  widget.isEditing ? 'حفظ التعديلات' : 'حفظ القراءة',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveMeasurement(BuildContext context) async {
    String typeLabel = '';
    String valueCombined = '';

    if (_selectedMeasurement == 'blood_pressure') {
      typeLabel = 'ضغط الدم';
      valueCombined =
          '${_formValues['الانقباضي (SYS)']} / ${_formValues['الانبساطي (DIA)']} mmHg';
    } else if (_selectedMeasurement == 'glucose') {
      typeLabel = 'السكر';
      valueCombined = '${_formValues['القيمة (${_getUnit()})']} mg/dL';
    } else if (_selectedMeasurement == 'temperature') {
      typeLabel = 'درجة الحرارة';
      valueCombined = '${_formValues['القيمة (${_getUnit()})']} °C';
    } else if (_selectedMeasurement == 'weight') {
      typeLabel = 'الوزن';
      valueCombined = '${_formValues['القيمة (${_getUnit()})']} kg';
    }

    final currentProfile = context.read<ProfileProvider>().currentProfile;
    if (currentProfile == null) return;

    final newModelId = widget.isEditing && widget.initialData != null
        ? widget.initialData!.id
        : 'm_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(1000)}';

    final newTimestamp = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    String? pulseValue;
    String? mealContextValue;
    String? measurementMethodValue;

    if (_selectedMeasurement == 'blood_pressure' &&
        _formValues['النبض (Pulse)'] != null) {
      pulseValue = '${_formValues['النبض (Pulse)']} bpm';
    } else if (_selectedMeasurement == 'glucose' &&
        _selectedMealContext != null) {
      mealContextValue = _selectedMealContext;
    } else if (_selectedMeasurement == 'temperature' &&
        _selectedMeasurementMethod != null) {
      measurementMethodValue = _selectedMeasurementMethod;
    }

    final newMeasurement = BiometricReadingModel(
      id: newModelId,
      userId: currentProfile.id,
      type: typeLabel,
      value: valueCombined,
      isAbnormal: _calculateIsAbnormal(typeLabel, valueCombined),
      timestamp: newTimestamp,
      pulse: pulseValue,
      mealContext: mealContextValue,
      measurementMethod: measurementMethodValue,
      notes: _notesController.text.trim().isNotEmpty
          ? _notesController.text.trim()
          : null,
    );

    try {
      if (widget.isEditing) {
        await context.read<MeasurementsProvider>().updateMeasurement(newMeasurement);
        // Log update activity
        if (context.mounted) {
          context.read<AuditLogProvider>().logActivity(
            action: 'update',
            title: 'تحديث قياس',
            details: 'تم تحديث قراءة $typeLabel لـ "${currentProfile.name}".',
            profileId: currentProfile.id,
          );
        }
      } else {
        await context.read<MeasurementsProvider>().addMeasurement(newMeasurement);
        // Log creation activity
        if (context.mounted) {
          context.read<AuditLogProvider>().logActivity(
            action: 'update',
            title: 'إضافة قياس جديد',
            details: 'تمت إضافة قراءة $typeLabel جديدة لـ "${currentProfile.name}".',
            profileId: currentProfile.id,
          );
          // Trigger AI analysis on new measurements
          try {
            GeminiAnalyticsService().triggerAnalysis(currentProfile.id);
          } catch (_) {}
        }
      }

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.isEditing
                  ? 'تم تحديث القراءة بنجاح'
                  : 'تم إضافة القراءة بنجاح',
            ),
          ),
        );
        context.pop();
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('حدث خطأ: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Widget _buildMeasurementType(
    String title,
    IconData icon,
    String type,
    Color color,
  ) {
    bool isSelected = _selectedMeasurement == type;
    bool isDisabled = widget.isEditing && !isSelected;

    return GestureDetector(
      onTap: isDisabled
          ? null
          : () => setState(() => _selectedMeasurement = type),
      child: Opacity(
        opacity: isDisabled ? 0.5 : 1.0,
        child: Container(
          width: 100,
          decoration: BoxDecoration(
            color: isSelected ? color.withValues(alpha: 0.1) : Colors.white,
            border: Border.all(
              color: isSelected ? color : Colors.grey.shade300,
              width: isSelected ? 2 : 1,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: isSelected ? color : Colors.grey.shade600,
                size: 32,
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: TextStyle(
                  color: isSelected ? color : Colors.grey.shade700,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  fontSize: 12,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputField(
    String label, {
    double? min,
    double? max,
    String? initialValue,
  }) {
    return TextFormField(
      initialValue: initialValue,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      validator: (val) {
        if (min != null && max != null) {
          return InputValidators.validateNumberRange(val, min, max, label);
        }
        return InputValidators.validateRequired(val, label);
      },
      onSaved: (val) {
        if (val != null) _formValues[label] = val;
      },
    );
  }

  Widget _buildPickerContainer(String text, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade400),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(text, style: const TextStyle(fontSize: 16)),
          Icon(icon, color: AppTheme.azureBlue, size: 20),
        ],
      ),
    );
  }

  String _getUnit() {
    switch (_selectedMeasurement) {
      case 'glucose':
        return 'mg/dL';
      case 'temperature':
        return '°C';
      case 'weight':
        return 'kg';
      default:
        return '';
    }
  }
}
