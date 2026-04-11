import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/input_validators.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/providers/health_record_provider.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../../core/widgets/searchable_dropdown.dart';
import '../../../models/medication_model.dart';
import '../../../models/medication_repository.dart';
import '../../../models/user_repository.dart';
import '../../../models/reference_data_repository.dart';
import '../../../models/user_model.dart';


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

  String _selectedFrequency = 'يومياً';
  String _selectedType = 'أقراص';
  String _selectedStatus = 'نشط';
  DateTime? _startDate;
  DateTime? _endDate;

  List<String> _frequencies = ['يومياً'];
  List<String> _doctorNames = [];
  List<String> _medicationNames = [];
  List<String> _medicationTypes = [];
  final List<String> _statusesList = ['نشط', 'مكتمل', 'متوقف مؤقتاً'];
  bool _isDataLoading = true;

  final _refRepo = ReferenceDataRepository();
  final _userRepo = UserRepository();

  @override
  void initState() {
    super.initState();
    _loadReferenceData();
    if (widget.isEditing && widget.initialData != null) {
      _nameController.text = widget.initialData!['name'] ?? widget.initialData!['title'] ?? '';
      _dosageController.text = widget.initialData!['dosage'] ?? '';
      _doctorController.text = widget.initialData!['doctorName'] ?? widget.initialData!['doctor'] ?? '';
      _notesController.text = widget.initialData!['notes'] ?? '';
      _selectedType = widget.initialData!['type'] ?? 'أقراص';
      _selectedFrequency = widget.initialData!['frequency'] ?? 'يومياً';
      _selectedStatus = widget.initialData!['status'] ?? 'نشط';
      
      if (widget.initialData!['startDate'] != null) {
        _startDate = DateTime.tryParse(widget.initialData!['startDate']);
      }
      if (widget.initialData!['endDate'] != null) {
        _endDate = DateTime.tryParse(widget.initialData!['endDate']);
      }
    }
  }

  Future<void> _loadReferenceData() async {
    try {
      final results = await Future.wait([
        _refRepo.getFrequencies(),
        _refRepo.getMedicationNames(),
        _refRepo.getMedicationTypes(),
        _userRepo.getDoctors(),
      ]);

      if (mounted) {
        setState(() {
          _frequencies = results[0] as List<String>;
          _medicationNames = results[1] as List<String>;
          _medicationTypes = results[2] as List<String>;
          _doctorNames = (results[3] as List<UserModel>)
              .map((u) => u.name.isNotEmpty ? u.name : 'د. ${u.id.substring(0, 5)}')
              .toList();
          
          if (!_frequencies.contains(_selectedFrequency)) {
            _selectedFrequency = _frequencies.isNotEmpty ? _frequencies.first : 'يومياً';
          }
          if (!_medicationTypes.contains(_selectedType)) {
            _selectedType = _medicationTypes.isNotEmpty ? _medicationTypes.first : 'أقراص';
          }
          
          _isDataLoading = false;
        });
      }
    } catch (e) {
      AppLogger.error('Error loading reference data', e);
      if (mounted) {
        setState(() => _isDataLoading = false);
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
      body: _isDataLoading 
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildSectionTitle('المعلومات الأساسية'),
              const SizedBox(height: 16),
              
              const Text('اسم الدواء', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              SearchableDropdown(
                hintText: 'ابحث عن الدواء أو أدخله يدوياً',
                value: _nameController.text.isEmpty ? null : _nameController.text,
                items: _medicationNames,
                itemAsString: (val) => val,
                allowAdd: true,
                onChanged: (val) => setState(() => _nameController.text = val ?? ''),
                validator: (val) => InputValidators.validateRequired(val, 'اسم الدواء'),
              ),
              
              const SizedBox(height: 16),
              const Text('نوع الدواء', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              SearchableDropdown(
                hintText: 'اختر نوع الدواء',
                value: _selectedType,
                items: _medicationTypes,
                itemAsString: (val) => val,
                allowAdd: true,
                onChanged: (val) => setState(() => _selectedType = val ?? 'أقراص'),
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
              const Text('تكرار الاستخدام', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _frequencies.contains(_selectedFrequency) ? _selectedFrequency : null,
                decoration: const InputDecoration(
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
              const SizedBox(height: 16),
              const Text('حالة الدواء', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _statusesList.contains(_selectedStatus) ? _selectedStatus : null,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.info_outline),
                ),
                items: _statusesList.map((String status) {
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

              const SizedBox(height: 24),
              _buildSectionTitle('التاريخ والطبيب'),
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
              
              const SizedBox(height: 16),
              const Text('الطبيب المعالج', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              SearchableDropdown(
                hintText: 'اختر الطبيب المسجل في النظام',
                value: _doctorController.text.isEmpty ? null : _doctorController.text,
                items: _doctorNames,
                itemAsString: (val) => val,
                allowAdd: true,
                onChanged: (val) => setState(() => _doctorController.text = val ?? ''),
                validator: (val) => InputValidators.validateRequired(val, 'اسم الطبيب'),
              ),

              const SizedBox(height: 24),
              _buildSectionTitle('معلومات إضافية'),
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

                    final model = MedicationModel(
                      id: modelId,
                      healthRecordId: 'hr_${currentProfile.id}',
                      name: _nameController.text.trim(),
                      type: _selectedType,
                      dosage: _dosageController.text.trim(),
                      frequency: _selectedFrequency,
                      status: _selectedStatus,
                      startDate: _startDate,
                      endDate: _endDate,
                      doctor: _doctorController.text.trim(),
                      notes: _notesController.text.trim(),
                    );

                    try {
                      if (widget.isEditing) {
                        await MedicationRepository().update(model);
                      } else {
                        await hrProvider.addMedication(model);
                      }

                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(widget.isEditing ? 'تم تعديل الدواء بنجاح' : 'تم إضافة الدواء بنجاح')),
                        );
                        context.pop();
                      }
                    } catch (e) {
                      AppLogger.error('Failed to save medication', e);
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('فشل في حفظ البيانات. حاول مرة أخرى.')),
                        );
                      }
                    }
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

