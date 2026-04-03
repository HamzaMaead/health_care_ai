import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/input_validators.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/health_record_provider.dart';
import '../../../models/medication_model.dart';
import '../../../models/medication_repository.dart';


class AddMedicationScreen extends StatefulWidget {
  final bool isEditing;
  final Map<String, dynamic>? initialData;

  const AddMedicationScreen({
    super.key,
    this.isEditing = false,
    this.initialData,
  });

  @override
  State<AddMedicationScreen> createState() => _AddMedicationScreenState();
}

class _AddMedicationScreenState extends State<AddMedicationScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _dosageController = TextEditingController();
  final _doctorController = TextEditingController();
  final _notesController = TextEditingController();

  String _selectedFrequency = 'مرة يومياً';
  DateTime? _startDate;
  DateTime? _endDate;

  final List<String> _frequencies = [
    'مرة يومياً',
    'مرتين يومياً',
    'ثلاث مرات يومياً',
    'عند اللزوم',
    'أسبوعياً',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.isEditing && widget.initialData != null) {
      _nameController.text = widget.initialData!['title'] ?? '';
      _dosageController.text = widget.initialData!['dosage'] ?? widget.initialData!['type'] ?? '';
      _doctorController.text = widget.initialData!['doctor'] ?? '';
      _notesController.text = widget.initialData!['notes'] ?? '';

      final initFrequency = widget.initialData!['frequency'];
      if (initFrequency != null && _frequencies.contains(initFrequency)) {
        _selectedFrequency = initFrequency;
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dosageController.dispose();
    _doctorController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStartDate ? (_startDate ?? DateTime.now()) : (_endDate ?? DateTime.now()),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'تعديل دواء' : 'إضافة دواء جديد'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildSectionTitle('المعلومات الأساسية'),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'اسم الدواء',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.medication),
                ),
                validator: (val) => InputValidators.validateRequired(val, 'اسم الدواء'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _dosageController,
                decoration: const InputDecoration(
                  labelText: 'الجرعة (مثال: 500 ملغ)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.scale),
                ),
                validator: (val) => InputValidators.validateRequired(val, 'الجرعة'),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedFrequency,
                decoration: const InputDecoration(
                  labelText: 'التكرار',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.repeat),
                ),
                items: _frequencies.map((String frequency) {
                  return DropdownMenuItem<String>(
                    value: frequency,
                    child: Text(frequency),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedFrequency = newValue!;
                  });
                },
              ),
              const SizedBox(height: 24),
              _buildSectionTitle('التاريخ والمواعيد'),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => _selectDate(context, true),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'تاريخ البدء',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.calendar_today),
                        ),
                        child: Text(
                          _startDate != null
                              ? '${_startDate!.year}/${_startDate!.month}/${_startDate!.day}'
                              : 'اختر التاريخ',
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: InkWell(
                      onTap: () => _selectDate(context, false),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'تاريخ الانتهاء (اختياري)',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.event),
                        ),
                        child: Text(
                          _endDate != null
                              ? '${_endDate!.year}/${_endDate!.month}/${_endDate!.day}'
                              : 'اختر التاريخ',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _buildSectionTitle('معلومات إضافية'),
              const SizedBox(height: 16),
              TextFormField(
                controller: _doctorController,
                decoration: const InputDecoration(
                  labelText: 'الطبيب الواصف (اختياري)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'ملاحظات',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    final currentProfile = context.read<HealthRecordProvider>().profileProvider.currentProfile;
                    if (currentProfile == null) return;
                    
                    final hrProvider = context.read<HealthRecordProvider>();
                    final modelId = widget.isEditing && widget.initialData != null 
                        ? widget.initialData!['id'] 
                        : 'med_${DateTime.now().millisecondsSinceEpoch}';

                    String extras = '';
                    if (_startDate != null) extras += 'تاريخ البدء: ${_startDate!.year}/${_startDate!.month}/${_startDate!.day}\n';
                    if (_endDate != null) extras += 'تاريخ الانتهاء: ${_endDate!.year}/${_endDate!.month}/${_endDate!.day}\n';
                    if (_doctorController.text.isNotEmpty) extras += 'الطبيب: ${_doctorController.text}\n';
                    extras += _notesController.text;

                    final model = MedicationModel(
                      id: modelId,
                      healthRecordId: 'hr_${currentProfile.id}',
                      name: _nameController.text.trim(),
                      dosage: _dosageController.text.trim(),
                      frequency: _selectedFrequency,
                      notes: extras.trim(),
                    );

                    if (widget.isEditing) {
                      await MedicationRepository().update(model);
                      hrProvider.updateRecord('medications', modelId, {
                        'id': modelId,
                        'title': model.name,
                        'subtitle': model.dosage,
                        'status': 'معدّل',
                      });
                    } else {
                      await hrProvider.addMedication(model);
                    }

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(widget.isEditing ? 'تم تعديل الدواء بنجاح' : 'تم إضافة الدواء بنجاح')),
                    );
                    Navigator.pop(context);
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
