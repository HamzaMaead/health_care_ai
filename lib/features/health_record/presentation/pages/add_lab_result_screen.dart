import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/input_validators.dart';
import '../../../../core/providers/health_record_provider.dart';
import '../../../models/lab_result_model.dart';


class AddLabResultScreen extends StatefulWidget {
  final bool isEditing;
  final Map<String, dynamic>? initialData;

  const AddLabResultScreen({
    super.key,
    this.isEditing = false,
    this.initialData,
  });

  @override
  State<AddLabResultScreen> createState() => _AddLabResultScreenState();
}

class _AddLabResultScreenState extends State<AddLabResultScreen> {
  final _formKey = GlobalKey<FormState>();

  final _testNameController = TextEditingController();
  final _resultValueController = TextEditingController();
  final _referenceRangeController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime? _resultDate;
  String? _selectedFileName;

  @override
  void initState() {
    super.initState();
    if (widget.isEditing && widget.initialData != null) {
      _testNameController.text = widget.initialData!['testName'] ?? '';
      _resultValueController.text = widget.initialData!['resultValue'] ?? '';
      _referenceRangeController.text = widget.initialData!['referenceRange'] ?? '';
      _notesController.text = widget.initialData!['notes'] ?? '';

      final dateStr = widget.initialData!['date']?.toString();
      if (dateStr != null) {
        try {
          final normalizedDateStr = dateStr.replaceAll('/', '-');
          _resultDate = DateTime.tryParse(normalizedDateStr);
          if (_resultDate == null) {
             final parts = dateStr.split(RegExp(r'[/ -]'));
             if (parts.length >= 3) {
               _resultDate = DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
             }
          }
        } catch (_) {}
      }
    }
  }

  @override
  void dispose() {
    _testNameController.dispose();
    _resultValueController.dispose();
    _referenceRangeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _resultDate ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _resultDate) {
      setState(() {
        _resultDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'تعديل النتيجة المخبرية' : 'إضافة نتيجة مخبرية'),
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
                controller: _testNameController,
                decoration: const InputDecoration(
                  labelText: 'اسم التحليل (مثال: CBC)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.science),
                ),
                validator: (val) => InputValidators.validateRequired(val, 'اسم التحليل'),
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: () => _selectDate(context),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'تاريخ النتيجة',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(
                    _resultDate != null
                        ? '${_resultDate!.year}/${_resultDate!.month}/${_resultDate!.day}'
                        : 'اختر التاريخ',
                    style: TextStyle(
                      color: _resultDate != null ? Colors.black87 : Colors.black54,
                    ),
                  ),
                ),
              ),
              if (_resultDate == null)
                const Padding(
                  padding: EdgeInsets.only(top: 8.0, right: 12.0),
                  child: Text('الرجاء اختيار تاريخ النتيجة', style: TextStyle(color: Colors.red, fontSize: 12)),
                ),
              const SizedBox(height: 24),
              _buildSectionTitle('تفاصيل النتيجة'),
              const SizedBox(height: 16),
              TextFormField(
                controller: _resultValueController,
                decoration: const InputDecoration(
                  labelText: 'قيمة النتيجة (اختياري)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.numbers),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _referenceRangeController,
                decoration: const InputDecoration(
                  labelText: 'المعدل الطبيعي (اختياري)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.rule),
                ),
              ),
              const SizedBox(height: 24),
              _buildSectionTitle('الملفات والملاحظات'),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'ملاحظات إضافية',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade400, style: BorderStyle.solid),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.upload_file, size: 48, color: AppTheme.azureBlue),
                    const SizedBox(height: 8),
                    const Text('إرفاق تقرير التحليل'),
                    const SizedBox(height: 4),
                    Text(
                      'صورة ضوئية أو ملف PDF',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey.shade600),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton.icon(
                      onPressed: () {
                        showModalBottomSheet(
                          context: context,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                          ),
                          builder: (BuildContext context) {
                            return SafeArea(
                              child: Wrap(
                                children: [
                                  ListTile(
                                    leading: const Icon(Icons.camera_alt, color: AppTheme.azureBlue),
                                    title: const Text('التقاط صورة'),
                                    onTap: () async {
                                      Navigator.pop(context);
                                      final ImagePicker picker = ImagePicker();
                                      final XFile? image = await picker.pickImage(source: ImageSource.camera);
                                      if (image != null) {
                                        setState(() {
                                          _selectedFileName = image.name;
                                        });
                                      }
                                    },
                                  ),
                                  ListTile(
                                    leading: const Icon(Icons.document_scanner, color: AppTheme.azureBlue),
                                    title: const Text('مسح مستند ضوئياً / اختيار ملف'),
                                    onTap: () async {
                                      Navigator.pop(context);
                                      FilePickerResult? result = await FilePicker.platform.pickFiles(
                                        type: FileType.custom,
                                        allowedExtensions: ['pdf', 'jpg', 'png', 'jpeg'],
                                      );
                                      if (result != null) {
                                        setState(() {
                                          _selectedFileName = result.files.single.name;
                                        });
                                      }
                                    },
                                  ),
                                  ListTile(
                                    leading: const Icon(Icons.photo_library, color: AppTheme.azureBlue),
                                    title: const Text('اختيار من المعرض'),
                                    onTap: () async {
                                      Navigator.pop(context);
                                      final ImagePicker picker = ImagePicker();
                                      final XFile? image = await picker.pickImage(source: ImageSource.gallery);
                                      if (image != null) {
                                        setState(() {
                                          _selectedFileName = image.name;
                                        });
                                      }
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                      icon: const Icon(Icons.attach_file, size: 18),
                      label: Text(_selectedFileName ?? 'اختيار ملف'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey.shade200,
                        foregroundColor: Colors.black87,
                        elevation: 0,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () async {
                  if (_formKey.currentState!.validate() && _resultDate != null) {
                    final provider = context.read<HealthRecordProvider>();
                    if (provider.currentRecordId == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('السجل الصحي غير متوفر')),
                      );
                      return;
                    }
                    
                    final newRecord = LabResultModel(
                      id: widget.isEditing ? widget.initialData!['id'] : 'lab_${DateTime.now().millisecondsSinceEpoch}',
                      healthRecordId: provider.currentRecordId!,
                      type: _testNameController.text,
                      date: _resultDate!,
                      result: _resultValueController.text.isEmpty ? 'تم الاستلام' : _resultValueController.text,
                    );
                    
                    if (widget.isEditing) {
                      // context.read<HealthRecordProvider>().updateLabResult(newRecord);
                    } else {
                      await provider.addLabResult(newRecord);
                    }
                    
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(widget.isEditing ? 'تم تعديل النتيجة بنجاح' : 'تم إضافة النتيجة بنجاح')),
                      );
                      Navigator.pop(context);
                    }
                  } else if (_resultDate == null) {
                    setState(() {});
                  }
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: AppTheme.azureBlue,
                ),
                child: Text(widget.isEditing ? 'حفظ التعديلات' : 'حفظ النتيجة',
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
