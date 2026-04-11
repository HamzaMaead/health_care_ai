import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/input_validators.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/providers/health_record_provider.dart';
import '../../../models/visit_model.dart';
import '../../../models/visit_repository.dart';
import '../../../../core/widgets/searchable_dropdown.dart';
import '../../../models/user_repository.dart';
import '../../../../core/utils/app_logger.dart';

class AddVisitScreen extends StatefulWidget {
  final bool isEditing;
  final Map<String, dynamic>? initialData;

  const AddVisitScreen({
    super.key,
    this.isEditing = false,
    this.initialData,
  });

  @override
  State<AddVisitScreen> createState() => _AddVisitScreenState();
}

class _AddVisitScreenState extends State<AddVisitScreen> {
  final _formKey = GlobalKey<FormState>();

  final _reasonForVisitController = TextEditingController();
  final _diagnosisController = TextEditingController();
  final _treatmentController = TextEditingController();
  final _notesController = TextEditingController();

  String? _doctorName;
  DateTime? _visitDate;

  List<String> _doctorNames = [];
  bool _isDataLoading = true;

  final _userRepo = UserRepository();

  @override
  void initState() {
    super.initState();
    _loadReferenceData();
    if (widget.isEditing && widget.initialData != null) {
      _doctorName = widget.initialData!['doctorName'] ?? '';
      _reasonForVisitController.text = widget.initialData!['reasonForVisit'] ?? '';
      _diagnosisController.text = widget.initialData!['diagnosis'] ?? '';
      _treatmentController.text = widget.initialData!['treatment'] ?? '';
      _notesController.text = widget.initialData!['notes'] ?? '';

      final dateStr = widget.initialData!['date']?.toString();
      if (dateStr != null) {
        try {
          final normalizedDateStr = dateStr.replaceAll('/', '-');
          _visitDate = DateTime.tryParse(normalizedDateStr);
          if (_visitDate == null) {
             final parts = dateStr.split(RegExp(r'[/ -]'));
             if (parts.length >= 3) {
               _visitDate = DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
             }
          }
        } catch (_) {}
      }
    }
  }

  Future<void> _loadReferenceData() async {
    try {
      final doctors = await _userRepo.getDoctors();
      if (mounted) {
        setState(() {
          _doctorNames = doctors.map((u) => u.name).toList();
          _isDataLoading = false;
        });
      }
    } catch (e) {
      AppLogger.error('Error loading reference data for visits', e);
      if (mounted) setState(() => _isDataLoading = false);
    }
  }

  @override
  void dispose() {
    _reasonForVisitController.dispose();
    _diagnosisController.dispose();
    _treatmentController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _visitDate ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _visitDate) {
      setState(() {
        _visitDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'تعديل الزيارة الطبية' : 'إضافة زيارة طبية'),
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
              InkWell(
                onTap: () => _selectDate(context),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'تاريخ الزيارة',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(
                    _visitDate != null
                        ? '${_visitDate!.year}/${_visitDate!.month}/${_visitDate!.day}'
                        : 'اختر التاريخ',
                    style: TextStyle(
                      color: _visitDate != null ? Colors.black87 : Colors.black54,
                    ),
                  ),
                ),
              ),
              if (_visitDate == null)
                const Padding(
                  padding: EdgeInsets.only(top: 8.0, right: 12.0),
                  child: Text('الرجاء اختيار تاريخ الزيارة', style: TextStyle(color: Colors.red, fontSize: 12)),
                ),
              const SizedBox(height: 16),
              SearchableDropdown(
                hintText: 'اسم الطبيب',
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
              _buildReasonField(),
              const SizedBox(height: 24),
              _buildSectionTitle('التشخيص والعلاج'),
              const SizedBox(height: 16),
              TextFormField(
                controller: _diagnosisController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'التشخيص (اختياري)',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _treatmentController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'خطة العلاج / الأدوية المتفق عليها (اختياري)',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 24),
              _buildSectionTitle('ملاحظات إضافية'),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'ملاحظات إضافية من الطبيب أو المريض',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () async {
                  if (_formKey.currentState!.validate() && _visitDate != null) {
                    final currentProfile = context.read<HealthRecordProvider>().profileProvider.currentProfile;
                    if (currentProfile == null) return;
                    
                    final hrProvider = context.read<HealthRecordProvider>();
                    final modelId = widget.isEditing && widget.initialData != null 
                        ? widget.initialData!['id'] 
                        : 'visit_${DateTime.now().millisecondsSinceEpoch}';

                    final model = VisitModel(
                      id: modelId,
                      healthRecordId: 'hr_${currentProfile.id}',
                      date: _visitDate!,
                      doctorName: _doctorName?.trim() ?? '',
                      reasonForVisit: _reasonForVisitController.text.trim(),
                      diagnosis: _diagnosisController.text.trim(),
                      treatment: _treatmentController.text.trim(),
                      notes: _notesController.text.trim(),
                    );

                    if (widget.isEditing) {
                      await VisitRepository().update(model);
                    } else {
                      await hrProvider.addVisit(model);
                    }

                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(widget.isEditing ? 'تم تعديل الزيارة بنجاح' : 'تم حفظ الزيارة بنجاح')),
                      );
                      context.pop();
                    }
                  } else if (_visitDate == null) {
                    setState(() {});
                  }
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: AppTheme.azureBlue,
                ),
                child: Text(widget.isEditing ? 'حفظ التعديلات' : 'حفظ الزيارة',
                    style: const TextStyle(fontSize: 16, color: AppTheme.pureWhite)),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReasonField() {
     return TextFormField(
       controller: _reasonForVisitController,
       decoration: const InputDecoration(
         labelText: 'سبب الزيارة',
         border: OutlineInputBorder(),
         prefixIcon: Icon(Icons.help_outline),
       ),
       validator: (val) => InputValidators.validateRequired(val, 'سبب الزيارة'),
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
