import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import '../../../../core/theme/app_theme.dart';

class GenericRecordEditScreen extends StatefulWidget {
  final String screenTitle;
  final Map<String, dynamic> initialData;
  final bool showAttachmentField;
  final String? initialAttachedFileName;

  const GenericRecordEditScreen({
    super.key,
    required this.screenTitle,
    required this.initialData,
    this.showAttachmentField = false,
    this.initialAttachedFileName,
  });

  @override
  State<GenericRecordEditScreen> createState() => _GenericRecordEditScreenState();
}

class _GenericRecordEditScreenState extends State<GenericRecordEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _controllers = {};
  String? _selectedFileName;

  @override
  void initState() {
    super.initState();
    widget.initialData.forEach((key, value) {
      if (key != 'fileUrl' && key != 'isDicom' && key != 'fileName') {
        _controllers[key] = TextEditingController(text: value?.toString() ?? '');
      }
    });
    _selectedFileName = widget.initialAttachedFileName;
  }

  @override
  void dispose() {
    for (var controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.screenTitle),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'المعلومات الأساسية',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.azureBlue,
                    ),
              ),
              const SizedBox(height: 16),
              ..._controllers.entries.map((entry) {
                final keyStr = _getReadableLabel(entry.key);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: TextFormField(
                    controller: entry.value,
                    decoration: InputDecoration(
                      labelText: keyStr,
                      border: const OutlineInputBorder(),
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'يرجى إدخال $keyStr';
                      }
                      return null;
                    },
                  ),
                );
              }),
              if (widget.showAttachmentField) ...[
                const SizedBox(height: 24),
                Text(
                  'الملف المرفق',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.azureBlue,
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
                      const Text('تحديث الملف المرفق'),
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
              ],
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('تم حفظ التعديلات بنجاح')),
                    );
                    Navigator.pop(context);
                  }
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: AppTheme.azureBlue,
                ),
                child: const Text('حفظ التعديلات', style: TextStyle(fontSize: 16, color: AppTheme.pureWhite)),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  String _getReadableLabel(String key) {
    switch (key) {
      case 'title': return 'العنوان / الاسم';
      case 'date': return 'التاريخ';
      case 'status': return 'الحالة';
      case 'notes': return 'الملاحظات';
      case 'doctor': return 'الطبيب المعالج';
      case 'imagingType': return 'نوع التصوير';
      case 'testName': return 'اسم التحليل';
      default: return key;
    }
  }
}
