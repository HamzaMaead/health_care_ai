import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/input_validators.dart';
import '../../../../core/providers/health_record_provider.dart';
import '../../../models/diagnosis_model.dart';
import '../../../models/diagnosis_repository.dart';


class AddDiagnosisScreen extends StatefulWidget {
  final bool isEditing;
  final Map<String, dynamic>? initialData;

  const AddDiagnosisScreen({
    super.key,
    this.isEditing = false,
    this.initialData,
  });

  @override
  State<AddDiagnosisScreen> createState() => _AddDiagnosisScreenState();
}

class _AddDiagnosisScreenState extends State<AddDiagnosisScreen> {
  final _formKey = GlobalKey<FormState>();

  final _diagnosisNameController = TextEditingController();
  final _doctorNameController = TextEditingController();
  final _notesController = TextEditingController();

  String _selectedStatus = 'مستقرة';
  DateTime? _diagnosisDate;

  final List<String> _statuses = [
    'مستقرة',
    'تحت المراقبة',
    'حرجة',
    'متعافي',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.isEditing && widget.initialData != null) {
      _diagnosisNameController.text = widget.initialData!['title'] ?? '';
      _doctorNameController.text = widget.initialData!['doctor'] ?? '';
      
      final initStatus = widget.initialData!['status'];
      if (initStatus != null && _statuses.contains(initStatus)) {
        _selectedStatus = initStatus;
      }
      
      final dateStr = widget.initialData!['date']?.toString();
      if (dateStr != null) {
        try {
          // Attempt to parse 'YYYY/MM/DD' or 'YYYY-MM-DD'
          final normalizedDateStr = dateStr.replaceAll('/', '-');
          _diagnosisDate = DateTime.tryParse(normalizedDateStr);
          if (_diagnosisDate == null) {
             final parts = dateStr.split(RegExp(r'[/ -]'));
             if (parts.length >= 3) {
               _diagnosisDate = DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
             }
          }
        } catch (_) {}
      }
    }
  }

  @override
  void dispose() {
    _diagnosisNameController.dispose();
    _doctorNameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _diagnosisDate ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _diagnosisDate) {
      setState(() {
        _diagnosisDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'تعديل تشخيص' : 'إضافة تشخيص جديد'),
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
                controller: _diagnosisNameController,
                decoration: const InputDecoration(
                  labelText: 'اسم التشخيص (مثال: السكري من النوع الأول)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.local_hospital),
                ),
                validator: (val) => InputValidators.validateRequired(val, 'اسم التشخيص'),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedStatus,
                decoration: const InputDecoration(
                  labelText: 'الحالة الحالية',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.monitor_heart),
                ),
                items: _statuses.map((String status) {
                  return DropdownMenuItem<String>(
                    value: status,
                    child: Text(status),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedStatus = newValue!;
                  });
                },
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: () => _selectDate(context),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'تاريخ التشخيص',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(
                    _diagnosisDate != null
                        ? '${_diagnosisDate!.year}/${_diagnosisDate!.month}/${_diagnosisDate!.day}'
                        : 'اختر التاريخ',
                  ),
                ),
              ),
              if (_diagnosisDate == null) 
                 const Padding(
                   padding: EdgeInsets.only(top: 8.0),
                   child: Text('يرجى اختيار تاريخ التشخيص', style: TextStyle(color: Colors.red, fontSize: 12)),
                 ),
                 
              const SizedBox(height: 24),
              _buildSectionTitle('الطبيب والملاحظات'),
              const SizedBox(height: 16),
              TextFormField(
                controller: _doctorNameController,
                decoration: const InputDecoration(
                  labelText: 'اسم الطبيب المعالج',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (val) => InputValidators.validateRequired(val, 'اسم الطبيب'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'ملاحظات إضافية (اختياري)',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () async {
                  if (_formKey.currentState!.validate() && _diagnosisDate != null) {
                    final currentProfile = context.read<HealthRecordProvider>().profileProvider.currentProfile;
                    if (currentProfile == null) return;
                    
                    final hrProvider = context.read<HealthRecordProvider>();
                    final modelId = widget.isEditing && widget.initialData != null 
                        ? widget.initialData!['id'] 
                        : 'diag_${DateTime.now().millisecondsSinceEpoch}';

                    final model = DiagnosisModel(
                      id: modelId,
                      healthRecordId: 'hr_${currentProfile.id}',
                      diagnosis: '${_diagnosisNameController.text} (طبيب: ${_doctorNameController.text})',
                      date: _diagnosisDate!,
                      notes: 'الحالة: $_selectedStatus\nملاحظات: ${_notesController.text}',
                    );
                    
                    if (widget.isEditing) {
                      await DiagnosisRepository().update(model);
                      hrProvider.updateRecord('diagnoses', modelId, {
                        'id': modelId,
                        'title': model.diagnosis,
                        'subtitle': model.date.toString().substring(0, 10),
                        'status': 'معدّل',
                      });
                    } else {
                      await hrProvider.addDiagnosis(model);
                    }
                    
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(widget.isEditing ? 'تم تعديل التشخيص بنجاح' : 'تم إضافة التشخيص بنجاح')),
                    );
                    Navigator.pop(context);
                  } else if (_diagnosisDate == null) {
                    setState(() {});
                  }
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: AppTheme.azureBlue,
                ),
                child: Text(widget.isEditing ? 'حفظ التعديلات' : 'حفظ',
                    style: const TextStyle(fontSize: 16, color: AppTheme.pureWhite)),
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
