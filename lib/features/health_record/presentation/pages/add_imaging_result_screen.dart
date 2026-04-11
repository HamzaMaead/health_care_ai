import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/input_validators.dart';
import '../../../../core/providers/health_record_provider.dart';
import '../../../../core/services/file_storage_service.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../models/imaging_result_model.dart';
import '../../../models/imaging_result_repository.dart';


class AddImagingResultScreen extends StatefulWidget {
  final bool isEditing;
  final Map<String, dynamic>? initialData;

  const AddImagingResultScreen({
    super.key,
    this.isEditing = false,
    this.initialData,
  });

  @override
  State<AddImagingResultScreen> createState() => _AddImagingResultScreenState();
}

class _AddImagingResultScreenState extends State<AddImagingResultScreen> {
  final _formKey = GlobalKey<FormState>();

  String? _selectedImagingType;
  final _findingsController = TextEditingController();
  final _radiologistNameController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime? _resultDate;
  String? _selectedFileName;
  File? _selectedFile;
  bool _isSaving = false;

  final List<String> _imagingTypes = [
    'أشعة سينية (X-Ray)',
    'رنين مغناطيسي (MRI)',
    'أشعة مقطعية (CT Scan)',
    'موجات صوتية (Ultrasound)',
    'أخرى'
  ];

  @override
  void initState() {
    super.initState();
    if (widget.isEditing && widget.initialData != null) {
      final initType = widget.initialData!['imagingType'];
      if (initType != null && _imagingTypes.contains(initType)) {
        _selectedImagingType = initType;
      } else {
        _selectedImagingType = _imagingTypes.first; // fallback
      }

      _findingsController.text = widget.initialData!['findings'] ?? '';
      _radiologistNameController.text = widget.initialData!['radiologistName'] ?? '';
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
    _findingsController.dispose();
    _radiologistNameController.dispose();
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
        title: Text(widget.isEditing ? 'تعديل نتيجة التصوير' : 'إضافة نتيجة تصوير'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildSectionTitle('معلومات التصوير'),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedImagingType,
                decoration: const InputDecoration(
                  labelText: 'نوع التصوير',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.image_search),
                ),
                hint: const Text('اختر نوع التصوير'),
                validator: (val) => val == null ? 'الرجاء اختيار نوع التصوير' : null,
                items: _imagingTypes.map((String type) {
                  return DropdownMenuItem<String>(
                    value: type,
                    child: Text(type),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedImagingType = newValue;
                  });
                },
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: () => _selectDate(context),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'تاريخ التصوير',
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
                  child: Text('الرجاء اختيار تاريخ التصوير', style: TextStyle(color: Colors.red, fontSize: 12)),
                ),
              const SizedBox(height: 24),
              _buildSectionTitle('النتائج والتفاصيل'),
              const SizedBox(height: 16),
              TextFormField(
                controller: _findingsController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'النتائج (Findings)',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                validator: (val) => InputValidators.validateRequired(val, 'النتائج'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _radiologistNameController,
                decoration: const InputDecoration(
                  labelText: 'اسم طبيب الأشعة (اختياري)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
              ),
              const SizedBox(height: 24),
              _buildSectionTitle('الملفات والملاحظات'),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                maxLines: 2,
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
                    const Icon(Icons.photo_library, size: 48, color: AppTheme.azureBlue),
                    const SizedBox(height: 8),
                    const Text('إرفاق التقرير كاملاً'),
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
                                          _selectedFile = File(image.path);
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
                                          _selectedFile = File(result.files.single.path!);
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
                                          _selectedFile = File(image.path);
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
                onPressed: _isSaving ? null : () async {
                  if (_formKey.currentState!.validate() && _resultDate != null) {
                    setState(() => _isSaving = true);
                    
                    final provider = context.read<HealthRecordProvider>();
                    final auth = context.read<AuthProvider>();
                    
                    if (provider.currentRecordId == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('السجل الصحي غير متوفر')),
                      );
                      setState(() => _isSaving = false);
                      return;
                    }

                    String? fileUrl = widget.initialData?['fileUrl'] ?? widget.initialData?['url'];
                    String? fileType = widget.initialData?['fileType'];

                    if (_selectedFile != null) {
                      final uploadResult = await FileStorageService().handleMedicalFile(
                        uid: auth.currentUser?.id ?? 'unknown',
                        file: _selectedFile!,
                        category: 'imaging',
                      );
                      fileUrl = uploadResult?.cloudUrl ?? uploadResult?.localPath;
                      fileType = _selectedFileName?.toLowerCase().endsWith('.pdf') == true ? 'pdf' : 'image';
                    }

                    final newRecord = ImagingResultModel(
                      id: widget.isEditing ? widget.initialData!['id'] : 'img_${DateTime.now().millisecondsSinceEpoch}',
                      healthRecordId: provider.currentRecordId!,
                      type: _selectedImagingType ?? 'أشعة مجهولة',
                      date: _resultDate!,
                      result: _findingsController.text.isEmpty ? 'تم الاستلام' : _findingsController.text,
                      radiologistName: _radiologistNameController.text.trim(),
                      notes: _notesController.text.trim(),
                      fileUrl: fileUrl,
                      fileType: fileType,
                    );
                    
                    try {
                      if (widget.isEditing) {
                        await ImagingResultRepository().update(newRecord);
                      } else {
                        await provider.addImagingResult(newRecord);
                      }
                      
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(widget.isEditing ? 'تم تعديل النتيجة بنجاح' : 'تم إضافة النتيجة بنجاح')),
                        );
                        context.pop();
                      }
                    } catch (e) {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('حدث خطأ أثناء الحفظ: $e')),
                        );
                      }
                    } finally {
                      if (mounted) setState(() => _isSaving = false);
                    }
                  } else if (_resultDate == null) {
                    setState(() {});
                  }
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: AppTheme.azureBlue,
                ),
                child: _isSaving
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : Text(widget.isEditing ? 'حفظ التعديلات' : 'حفظ النتيجة',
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
