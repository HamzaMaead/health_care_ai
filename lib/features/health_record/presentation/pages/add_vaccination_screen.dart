import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/input_validators.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/health_record_provider.dart';
import '../../../models/vaccination_model.dart';
import '../../../models/vaccination_repository.dart';


class AddVaccinationScreen extends StatefulWidget {
  final bool isEditing;
  final Map<String, dynamic>? initialData;

  const AddVaccinationScreen({
    super.key,
    this.isEditing = false,
    this.initialData,
  });

  @override
  State<AddVaccinationScreen> createState() => _AddVaccinationScreenState();
}

class _AddVaccinationScreenState extends State<AddVaccinationScreen> {
  final _formKey = GlobalKey<FormState>();

  final _vaccineNameController = TextEditingController();
  final _lotNumberController = TextEditingController();

  DateTime? _administeredDate;
  DateTime? _nextDoseDate;

  @override
  void initState() {
    super.initState();
    if (widget.isEditing && widget.initialData != null) {
      _vaccineNameController.text = widget.initialData!['title'] ?? '';
      _lotNumberController.text = widget.initialData!['lotNumber'] ?? '';
      
      final dateStr = widget.initialData!['date']?.toString();
      if (dateStr != null) {
        try {
          final normalizedDateStr = dateStr.replaceAll('/', '-').split('\n').first.replaceAll('تاريخ الجرعة: ', '').trim();
          _administeredDate = DateTime.tryParse(normalizedDateStr);
          if (_administeredDate == null) {
             final parts = normalizedDateStr.split(RegExp(r'[/ -]'));
             if (parts.length >= 3) {
               _administeredDate = DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
             }
          }
        } catch (_) {}
      }

      final nextDateStr = widget.initialData!['nextDate']?.toString();
      if (nextDateStr != null && nextDateStr != 'غير محدد') {
        try {
          final normalizedNextDateStr = nextDateStr.replaceAll('/', '-').replaceAll('الجرعة التالية: ', '').trim();
          _nextDoseDate = DateTime.tryParse(normalizedNextDateStr);
          if (_nextDoseDate == null) {
             final parts = normalizedNextDateStr.split(RegExp(r'[/ -]'));
             if (parts.length >= 3) {
               _nextDoseDate = DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
             }
          }
        } catch (_) {}
      }
    }
  }

  @override
  void dispose() {
    _vaccineNameController.dispose();
    _lotNumberController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, bool isNextDose) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isNextDose ? (_nextDoseDate ?? DateTime.now()) : (_administeredDate ?? DateTime.now()),
      firstDate: isNextDose ? DateTime.now() : DateTime(1900),
      lastDate: isNextDose ? DateTime(2101) : DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        if (isNextDose) {
          _nextDoseDate = picked;
        } else {
          _administeredDate = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'تعديل تطعيم' : 'إضافة تطعيم جديد'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildSectionTitle('معلومات التطعيم'),
              const SizedBox(height: 16),
              TextFormField(
                controller: _vaccineNameController,
                decoration: const InputDecoration(
                  labelText: 'اسم التطعيم (مثال: لقاح الإنفلونزا السنوي)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.vaccines),
                ),
                validator: (val) => InputValidators.validateRequired(val, 'اسم التطعيم'),
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: () => _selectDate(context, false),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'تاريخ أخذ اللقاح',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(
                    _administeredDate != null
                        ? '${_administeredDate!.year}/${_administeredDate!.month}/${_administeredDate!.day}'
                        : 'اختر التاريخ',
                    style: TextStyle(
                      color: _administeredDate != null ? Colors.black87 : Colors.black54,
                    ),
                  ),
                ),
              ),
              if (_administeredDate == null) // Basic validation message space
                 const Padding(
                  padding: EdgeInsets.only(top: 8.0, right: 12.0),
                  child: Text('الرجاء اختيار تاريخ أخذ اللقاح', style: TextStyle(color: Colors.red, fontSize: 12)),
                ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _lotNumberController,
                decoration: const InputDecoration(
                  labelText: 'رقم التشغيلة (Batch No)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.numbers),
                ),
                validator: (val) => InputValidators.validateRequired(val, 'رقم التشغيلة'),
              ),
              const SizedBox(height: 24),
              _buildSectionTitle('الجرعات القادمة (اختياري)'),
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  color: AppTheme.azureBlue.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.azureBlue.withValues(alpha: 0.3)),
                ),
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    const Icon(Icons.notifications_active, color: AppTheme.azureBlue),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'عند تحديد موعد الجرعة القادمة، سيتم إرسال تنبيه في قسم "التذكيرات القادمة" بالصفحة الرئيسية تلقائياً.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.azureBlue),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: () => _selectDate(context, true),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'موعد الجرعة القادمة أو التنشيطية',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.event),
                  ),
                  child: Text(
                    _nextDoseDate != null
                        ? '${_nextDoseDate!.year}/${_nextDoseDate!.month}/${_nextDoseDate!.day}'
                        : 'اختر التاريخ',
                  ),
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () async {
                  if (_formKey.currentState!.validate() && _administeredDate != null) {
                     final currentProfile = context.read<HealthRecordProvider>().profileProvider.currentProfile;
                     if (currentProfile == null) return;
                     
                     final hrProvider = context.read<HealthRecordProvider>();
                     
                     final modelId = widget.isEditing && widget.initialData != null
                         ? widget.initialData!['id']
                         : 'vac_${DateTime.now().millisecondsSinceEpoch}';

                     final model = VaccinationModel(
                       id: modelId,
                       healthRecordId: 'hr_${currentProfile.id}', // Best effort resolution
                       name: _vaccineNameController.text.trim(),
                       date: _administeredDate!,
                       notes: _lotNumberController.text.trim(),
                     );

                     if (widget.isEditing) {
                        await VaccinationRepository().update(model);
                        hrProvider.updateRecord('vaccinations', modelId, {
                          'id': modelId,
                          'title': model.name,
                          'subtitle': model.date.toString().substring(0, 10),
                          'status': 'معدّل',
                        });
                     } else {
                        await hrProvider.addVaccination(model);
                     }

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(widget.isEditing ? 'تم تعديل التطعيم بنجاح' : 'تم حفظ التطعيم بنجاح')),
                    );
                    Navigator.pop(context);
                  } else if (_administeredDate == null) {
                     setState(() {});
                  }
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: AppTheme.azureBlue,
                ),
                child: Text(widget.isEditing ? 'حفظ التعديلات' : 'حفظ', style: const TextStyle(fontSize: 16, color: AppTheme.pureWhite)),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppTheme.azureBlue,
          ),
    );
  }
}
