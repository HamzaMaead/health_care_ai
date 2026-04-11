import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/input_validators.dart';
import '../../../../core/providers/health_record_provider.dart';
import '../../../models/diagnosis_model.dart';
import '../../../models/diagnosis_repository.dart';
import '../../../../core/widgets/searchable_dropdown.dart';
import '../../../models/user_repository.dart';
import '../../../models/reference_data_repository.dart';
import '../../../models/user_model.dart';
import '../../../../core/utils/app_logger.dart';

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
  final _notesController = TextEditingController();

  String? _diagnosisName;
  String? _doctorName;
  String _selectedStatus = 'مستقرة';
  String _selectedSeverity = 'متوسطة';
  DateTime? _diagnosisDate;

  List<String> _diagnosisNames = [];
  List<String> _doctorNames = [];
  bool _isDataLoading = true;

  final _refRepo = ReferenceDataRepository();
  final _userRepo = UserRepository();

  final List<String> _statuses = [
    'مستقرة',
    'تحت المراقبة',
    'حرجة',
    'متعافي',
  ];

  final List<String> _severities = [
    'منخفضة',
    'متوسطة',
    'عالية',
    'حرجة',
  ];

  @override
  void initState() {
    super.initState();
    _loadReferenceData();
    if (widget.isEditing && widget.initialData != null) {
      _diagnosisName = widget.initialData!['title'] ?? widget.initialData!['diagnosis'] ?? '';
      _doctorName = widget.initialData!['doctor'] ?? widget.initialData!['doctorName'] ?? '';
      _notesController.text = widget.initialData!['notes'] ?? '';
      
      final initStatus = widget.initialData!['status'];
      if (initStatus != null && _statuses.contains(initStatus)) {
        _selectedStatus = initStatus;
      }
      
      final initSeverity = widget.initialData!['severity'];
      if (initSeverity != null && _severities.contains(initSeverity)) {
        _selectedSeverity = initSeverity;
      }
      
      final dateValue = widget.initialData!['date'];
      if (dateValue != null) {
        if (dateValue is DateTime) {
          _diagnosisDate = dateValue;
        } else if (dateValue is Timestamp) {
          _diagnosisDate = dateValue.toDate();
        } else {
          final dateStr = dateValue.toString();
          try {
            final normalizedDateStr = dateStr.replaceAll('/', '-');
            _diagnosisDate = DateTime.tryParse(normalizedDateStr);
            if (_diagnosisDate == null) {
              final parts = dateStr.split(RegExp(r'[/ -]'));
              if (parts.length >= 3) {
                // Handle DD/MM/YYYY or YYYY/MM/DD
                if (parts[0].length == 4) {
                  _diagnosisDate = DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
                } else {
                  _diagnosisDate = DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
                }
              }
            }
          } catch (_) {}
        }
      }
    }
  }

  Future<void> _loadReferenceData() async {
    try {
      final results = await Future.wait([
        _refRepo.getDiagnosisNames(),
        _userRepo.getDoctors(),
      ]);

      if (mounted) {
        setState(() {
          _diagnosisNames = results[0] as List<String>;
          _doctorNames = (results[1] as List<UserModel>).map((u) => u.name).toList();
          _isDataLoading = false;
        });
      }
    } catch (e) {
      AppLogger.error('Error loading reference data for diagnosis', e);
      if (mounted) setState(() => _isDataLoading = false);
    }
  }

  @override
  void dispose() {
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
              SearchableDropdown(
                hintText: 'اسم التشخيص (مثال: السكري من النوع الأول)',
                value: _diagnosisName,
                items: _diagnosisNames,
                itemAsString: (String item) => item,
                allowAdd: true,
                onChanged: (val) {
                  setState(() => _diagnosisName = val);
                },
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
              DropdownButtonFormField<String>(
                value: _selectedSeverity,
                decoration: const InputDecoration(
                  labelText: 'مستوى الخطورة',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.warning_amber),
                ),
                items: _severities.map((String severity) {
                  return DropdownMenuItem<String>(
                    value: severity,
                    child: Text(severity),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedSeverity = newValue!;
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
                      diagnosis: _diagnosisName?.trim() ?? '',
                      severity: _selectedSeverity,
                      status: _selectedStatus,
                      date: _diagnosisDate!,
                      doctor: _doctorName?.trim() ?? 'غير محدد',
                      notes: _notesController.text.trim(),
                    );
                    
                    if (widget.isEditing) {
                      await DiagnosisRepository().update(model);
                    } else {
                      await hrProvider.addDiagnosis(model);
                    }
                    
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(widget.isEditing ? 'تم تعديل التشخيص بنجاح' : 'تم إضافة التشخيص بنجاح')),
                      );
                      context.pop();
                    }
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
