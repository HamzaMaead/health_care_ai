import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/input_validators.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/providers/health_record_provider.dart';
import '../../../models/allergy_model.dart';
import '../../../models/allergy_repository.dart';
import '../../../../core/widgets/searchable_dropdown.dart';
import '../../../models/user_repository.dart';
import '../../../../core/utils/app_logger.dart';

class AddAllergyScreen extends StatefulWidget {
  final bool isEditing;
  final Map<String, dynamic>? initialData;

  const AddAllergyScreen({
    super.key,
    this.isEditing = false,
    this.initialData,
  });

  @override
  State<AddAllergyScreen> createState() => _AddAllergyScreenState();
}

class _AddAllergyScreenState extends State<AddAllergyScreen> {
  final _formKey = GlobalKey<FormState>();

  final _allergenController = TextEditingController();
  final _reactionController = TextEditingController();
  final _treatmentController = TextEditingController();
  final _notesController = TextEditingController();

  String _selectedAllergyType = 'دواء';
  String? _selectedSeverity;
  String? _doctorName;
  final Set<String> _selectedSymptoms = <String>{};
  DateTime? _onsetDate;

  List<String> _doctorNames = [];
  bool _isDataLoading = false;

  final _userRepo = UserRepository();

  final List<String> _allergyTypes = [
    'دواء',
    'غذاء',
    'بيئية',
    'أخرى',
  ];

  final List<String> _severities = [
    'خفيف',
    'متوسط',
    'حاد',
    'مهدد للحياة',
  ];

  final List<String> _symptoms = [
    'طفح جلدي',
    'حكة',
    'تورم',
    'عطاس',
    'سيلان الأنف',
    'ضيق تنفس',
    'غثيان',
    'قيء',
    'إسهال (Diarrhea)',
    'صدمة تحسسية (Anaphylaxis)',
  ];

  @override
  void initState() {
    super.initState();
    _loadReferenceData();
    if (widget.isEditing && widget.initialData != null) {
      _allergenController.text = widget.initialData!['title'] ?? widget.initialData!['allergen'] ?? '';
      _reactionController.text = widget.initialData!['symptoms'] ?? '';
      _notesController.text = widget.initialData!['notes'] ?? '';
      _treatmentController.text = widget.initialData!['treatment'] ?? '';
      _doctorName = widget.initialData!['doctor'] ?? widget.initialData!['doctorName'] ?? '';

      final initType = widget.initialData!['type'];
      if (initType != null && _allergyTypes.contains(initType)) {
        _selectedAllergyType = initType;
      }
      
      final initSeverity = widget.initialData!['severity'];
      if (initSeverity != null && _severities.contains(initSeverity)) {
        _selectedSeverity = initSeverity;
      }
      
      final dateStr = widget.initialData!['date']?.toString();
      if (dateStr != null) {
        try {
          final normalizedDateStr = dateStr.replaceAll('/', '-');
          _onsetDate = DateTime.tryParse(normalizedDateStr);
          if (_onsetDate == null) {
             final parts = dateStr.split(RegExp(r'[/ -]'));
             if (parts.length >= 3) {
               _onsetDate = DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
             }
          }
        } catch (_) {}
      }
    }
  }

  Future<void> _loadReferenceData() async {
    try {
      setState(() => _isDataLoading = true);
      final doctors = await _userRepo.getDoctors();
      if (mounted) {
        setState(() {
          _doctorNames = doctors.map((u) => u.name).toList();
          _isDataLoading = false;
        });
      }
    } catch (e) {
      AppLogger.error('Error loading doctors for allergy', e);
      if (mounted) setState(() => _isDataLoading = false);
    }
  }

  @override
  void dispose() {
    _allergenController.dispose();
    _reactionController.dispose();
    _treatmentController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _onsetDate ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _onsetDate) {
      setState(() {
        _onsetDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'تعديل حساسية' : 'إضافة حساسية جديدة'),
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
              TextFormField(
                controller: _allergenController,
                decoration: const InputDecoration(
                  labelText: 'المادة المسببة للحساسية (مثال: Penicillin)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.dangerous),
                ),
                validator: (val) => InputValidators.validateRequired(val, 'اسم المادة المسببة للحساسية'),
              ),
              const SizedBox(height: 16),
              SearchableDropdown(
                hintText: 'اسم الطبيب المعالج',
                value: _doctorName,
                items: _doctorNames,
                itemAsString: (String item) => item,
                allowAdd: true,
                onChanged: (val) {
                  setState(() => _doctorName = val);
                },
                validator: (val) => InputValidators.validateRequired(val, 'اسم الطبيب'),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedAllergyType,
                decoration: const InputDecoration(
                  labelText: 'نوع الحساسية',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category),
                ),
                items: _allergyTypes.map((String type) {
                  return DropdownMenuItem<String>(
                    value: type,
                    child: Text(type),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedAllergyType = newValue!;
                  });
                },
              ),
              const SizedBox(height: 24),
              _buildSectionTitle('الشدة والأعراض'),
              const SizedBox(height: 8),
              const Text('درجة الشدة:',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8.0,
                runSpacing: 8.0,
                children: _severities.map((String severity) {
                  return ChoiceChip(
                    label: Text(severity),
                    selected: _selectedSeverity == severity,
                    onSelected: (bool selected) {
                      setState(() {
                        _selectedSeverity = selected ? severity : null;
                      });
                    },
                    selectedColor: AppTheme.azureBlue.withValues(alpha: 0.2),
                    labelStyle: TextStyle(
                      color: _selectedSeverity == severity
                          ? AppTheme.azureBlue
                          : Colors.black87,
                      fontWeight: _selectedSeverity == severity
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  );
                }).toList(),
              ),
              if (_selectedSeverity == null) // Basic validation message space
                const Padding(
                  padding: EdgeInsets.only(top: 8.0),
                  child: Text('الرجاء اختيار درجة الشدة',
                      style: TextStyle(color: Colors.red, fontSize: 12)),
                ),
              const SizedBox(height: 16),
              const Text('الأعراض المصاحبة:',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8.0,
                runSpacing: 8.0,
                children: _symptoms.map((String symptom) {
                  return FilterChip(
                    label: Text(symptom),
                    selected: _selectedSymptoms.contains(symptom),
                    onSelected: (bool selected) {
                      setState(() {
                        if (selected) {
                          _selectedSymptoms.add(symptom);
                        } else {
                          _selectedSymptoms.remove(symptom);
                        }
                      });
                    },
                    selectedColor: AppTheme.azureBlue.withValues(alpha: 0.2),
                    checkmarkColor: AppTheme.azureBlue,
                    labelStyle: TextStyle(
                      color: _selectedSymptoms.contains(symptom)
                          ? AppTheme.azureBlue
                          : Colors.black87,
                    ),
                  );
                }).toList(),
              ),
              if (_selectedSymptoms.isEmpty) // Basic validation message space
                const Padding(
                  padding: EdgeInsets.only(top: 8.0),
                  child: Text('الرجاء اختيار عرض واحد على الأقل',
                      style: TextStyle(color: Colors.red, fontSize: 12)),
                ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _reactionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'وصف تفصيلي لرد الفعل (ما يحدث عند التعرض)',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                validator: (val) => InputValidators.validateRequired(val, 'وصف رد الفعل'),
              ),
              const SizedBox(height: 24),
              _buildSectionTitle('العلاج والمواعيد'),
              const SizedBox(height: 16),
              TextFormField(
                controller: _treatmentController,
                decoration: const InputDecoration(
                  labelText: 'العلاج المستخدم (مثال: Antihistamine)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.medical_services),
                ),
                validator: (val) => InputValidators.validateRequired(val, 'العلاج المستخدم'),
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: () => _selectDate(context),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'تاريخ بداية الحساسية (اختياري)',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(
                    _onsetDate != null
                        ? '${_onsetDate!.year}/${_onsetDate!.month}/${_onsetDate!.day}'
                        : 'اختر التاريخ',
                  ),
                ),
              ),
              const SizedBox(height: 24),
              _buildSectionTitle('معلومات إضافية'),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'ملاحظات إضافية للطبيب أو المريض',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () async {
                  if (_formKey.currentState!.validate() &&
                      _selectedSeverity != null &&
                      _selectedSymptoms.isNotEmpty) {
                    
                    final currentProfile = context.read<HealthRecordProvider>().profileProvider.currentProfile;
                    if (currentProfile == null) return;
                    
                    final hrProvider = context.read<HealthRecordProvider>();
                    final modelId = widget.isEditing && widget.initialData != null 
                        ? widget.initialData!['id'] 
                        : 'all_${DateTime.now().millisecondsSinceEpoch}';

                    String symptomsString = _selectedSymptoms.join(', ');
                    if (_reactionController.text.isNotEmpty) {
                       symptomsString += '\nرد الفعل: ${_reactionController.text}';
                    }

                    final model = AllergyModel(
                      id: modelId,
                      healthRecordId: 'hr_${currentProfile.id}',
                      allergen: _allergenController.text.trim(),
                      type: _selectedAllergyType,
                      severity: _selectedSeverity!,
                      symptoms: symptomsString.trim(),
                      date: _onsetDate ?? DateTime.now(),
                      treatment: _treatmentController.text.trim(),
                      doctor: _doctorName?.trim() ?? 'غير محدد',
                      notes: _notesController.text.trim(),
                    );

                    if (widget.isEditing) {
                      await AllergyRepository().update(model);
                      hrProvider.updateRecord('allergies', modelId, {
                        'id': modelId,
                        'title': model.allergen,
                        'subtitle': model.date.toString().substring(0, 10),
                        'type': model.type,
                        'severity': model.severity,
                        'status': 'معدّلة',
                      });
                    } else {
                      await hrProvider.addAllergy(model);
                    }

                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(widget.isEditing ? 'تم تعديل الحساسية بنجاح' : 'تم حفظ الحساسية بنجاح')),
                      );
                      context.pop();
                    }
                  } else if (_selectedSeverity == null ||
                      _selectedSymptoms.isEmpty) {
                    // Trigger rebuild to show custom error text for chips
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
