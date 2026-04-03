import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/input_validators.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/health_record_provider.dart';
import '../../../models/surgery_model.dart';
import '../../../models/surgery_repository.dart';


class AddSurgeryScreen extends StatefulWidget {
  final bool isEditing;
  final Map<String, dynamic>? initialData;

  const AddSurgeryScreen({
    super.key,
    this.isEditing = false,
    this.initialData,
  });

  @override
  State<AddSurgeryScreen> createState() => _AddSurgeryScreenState();
}

class _AddSurgeryScreenState extends State<AddSurgeryScreen> {
  final _formKey = GlobalKey<FormState>();

  final _procedureNameController = TextEditingController();
  final _surgeonNameController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime? _procedureDate;

  @override
  void initState() {
    super.initState();
    if (widget.isEditing && widget.initialData != null) {
      _procedureNameController.text = widget.initialData!['procedureName'] ?? '';
      _surgeonNameController.text = widget.initialData!['surgeonName'] ?? '';
      _notesController.text = widget.initialData!['notes'] ?? '';

      final dateStr = widget.initialData!['date']?.toString();
      if (dateStr != null) {
        try {
          final normalizedDateStr = dateStr.replaceAll('/', '-');
          _procedureDate = DateTime.tryParse(normalizedDateStr);
          if (_procedureDate == null) {
             final parts = dateStr.split(RegExp(r'[/ -]'));
             if (parts.length >= 3) {
               _procedureDate = DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
             }
          }
        } catch (_) {}
      }
    }
  }

  @override
  void dispose() {
    _procedureNameController.dispose();
    _surgeonNameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _procedureDate ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _procedureDate) {
      setState(() {
        _procedureDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'تعديل عملية / إجراء' : 'إضافة عملية / إجراء'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildSectionTitle('معلومات العملية'),
              const SizedBox(height: 16),
              TextFormField(
                controller: _procedureNameController,
                decoration: const InputDecoration(
                  labelText: 'اسم العملية أو الإجراء',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.medical_information),
                ),
                validator: (val) => InputValidators.validateRequired(val, 'اسم العملية'),
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: () => _selectDate(context),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'تاريخ العملية',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(
                    _procedureDate != null
                        ? '${_procedureDate!.year}/${_procedureDate!.month}/${_procedureDate!.day}'
                        : 'اختر التاريخ',
                    style: TextStyle(
                      color: _procedureDate != null ? Colors.black87 : Colors.black54,
                    ),
                  ),
                ),
              ),
              if (_procedureDate == null)
                const Padding(
                  padding: EdgeInsets.only(top: 8.0, right: 12.0),
                  child: Text('الرجاء اختيار تاريخ العملية', style: TextStyle(color: Colors.red, fontSize: 12)),
                ),
              const SizedBox(height: 24),
              _buildSectionTitle('تفاصيل إضافية'),
              const SizedBox(height: 16),
              TextFormField(
                controller: _surgeonNameController,
                decoration: const InputDecoration(
                  labelText: 'اسم الطبيب / الجراح (اختياري)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'ملاحظات وتفاصيل',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () async {
                  if (_formKey.currentState!.validate() && _procedureDate != null) {
                    final currentProfile = context.read<HealthRecordProvider>().profileProvider.currentProfile;
                    if (currentProfile == null) return;
                    
                    final hrProvider = context.read<HealthRecordProvider>();
                    final modelId = widget.isEditing && widget.initialData != null 
                        ? widget.initialData!['id'] 
                        : 'surg_${DateTime.now().millisecondsSinceEpoch}';

                    final model = SurgeryModel(
                      id: modelId,
                      healthRecordId: 'hr_${currentProfile.id}',
                      procedure: _procedureNameController.text.trim(),
                      date: _procedureDate!,
                      surgeon: _surgeonNameController.text.trim(),
                      hospital: '',
                      notes: _notesController.text.trim(),
                    );

                    if (widget.isEditing) {
                      await SurgeryRepository().update(model);
                      hrProvider.updateRecord('surgeries', modelId, {
                        'id': modelId,
                        'title': model.procedure,
                        'subtitle': model.date.toString().substring(0, 10),
                        'surgeonName': model.surgeon,
                        'hospital': model.hospital,
                        'status': 'معدّلة',
                      });
                    } else {
                      await hrProvider.addSurgery(model);
                    }

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(widget.isEditing ? 'تم تعديل العملية بنجاح' : 'تم حفظ العملية بنجاح')),
                    );
                    Navigator.pop(context);
                  } else if (_procedureDate == null) {
                    setState(() {});
                  }
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: AppTheme.azureBlue,
                ),
                child: Text(widget.isEditing ? 'حفظ التعديلات' : 'حفظ العملية',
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
