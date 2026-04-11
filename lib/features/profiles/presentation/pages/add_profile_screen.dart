import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/theme/app_theme.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/utils/input_validators.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/profile_provider.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../models/profile_model.dart';

class AddProfileScreen extends StatefulWidget {
  const AddProfileScreen({super.key});

  @override
  State<AddProfileScreen> createState() => _AddProfileScreenState();
}

class _AddProfileScreenState extends State<AddProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  DateTime? _selectedDate;
  String? _selectedGender;
  String? _selectedBloodType;
  bool _hasDiabetes = false;
  bool _hasHypertension = false;
  bool _hasOtherConditions = false;
  final TextEditingController _patientNameController = TextEditingController();
  final TextEditingController _otherConditionsController = TextEditingController();
  bool _consentGiven = false;
  String? _selectedRelationship;
  File? _profileImage;
  bool _isLoading = false;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(ImageSource source) async {
    final XFile? pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        _profileImage = File(pickedFile.path);
      });
    }
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt, color: AppTheme.azureBlue),
              title: const Text('التقاط صورة'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: AppTheme.azureBlue),
              title: const Text('اختيار من المعرض'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _showConsentPopup(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('موافقة'),
        content: const Text('أوافق على جمع ومعالجة بياناتي الصحية الحساسة لغرض تقديم الرعاية الصحية، وأقر بأنني اطلعت على سياسة الخصوصية.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إغلاق'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.azureBlue, foregroundColor: Colors.white),
            onPressed: () {
              setState(() => _consentGiven = true);
              Navigator.pop(context);
            },
            child: const Text('أوافق'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _patientNameController.dispose();
    _otherConditionsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'إنشاء ملف جديد',
          style: Theme.of(context).textTheme.displayLarge?.copyWith(
                color: Colors.black,
                fontSize: 20,
              ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_forward, color: Colors.black),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                'قائمة البيانات',
                style: Theme.of(context)
                    .textTheme
                    .displayLarge
                    ?.copyWith(fontSize: 18),
              ),
              const SizedBox(height: 24),
              // Patient Name Field
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: TextFormField(
                  controller: _patientNameController,
                  decoration: InputDecoration(
                    labelText: 'اسم المريض',
                    labelStyle: TextStyle(color: Colors.grey.shade600),
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                    hintText: 'مثال: أنا / ابني / زوجتي',
                    hintStyle:
                        TextStyle(color: Colors.grey.shade400, fontSize: 14),
                    prefixIcon: const Icon(Icons.person_outline,
                        color: AppTheme.azureBlue),
                    suffixIcon:
                        const Icon(Icons.person_outline, color: Colors.grey),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                  ),
                  validator: (val) =>
                      InputValidators.validateRequired(val, 'اسم المريض'),
                ),
              ),
              const SizedBox(height: 16),
              // Date of Birth
              FormField<DateTime>(
                validator: (val) {
                  if (_selectedDate == null) return 'يرجى اختيار تاريخ الميلاد';
                  return null;
                },
                builder: (state) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        onTap: () {
                          _selectDate(context).then((_) {
                            state.didChange(_selectedDate);
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: state.hasError ? Colors.red : Colors.grey.shade300),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.calendar_today_outlined, color: AppTheme.azureBlue),
                              const SizedBox(width: 12),
                              Text(
                                _selectedDate == null 
                                    ? 'تاريخ الميلاد *' 
                                    : '${_selectedDate!.year}-${_selectedDate!.month.toString().padLeft(2, '0')}-${_selectedDate!.day.toString().padLeft(2, '0')}',
                                style: TextStyle(
                                    color: _selectedDate == null ? Colors.grey.shade600 : Colors.black,
                                    fontSize: 16),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (state.hasError)
                        Padding(
                          padding: const EdgeInsets.only(right: 12, top: 4),
                          child: Text(state.errorText!, style: const TextStyle(color: Colors.red, fontSize: 12)),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              // Gender Dropdown
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    labelText: 'الجنس *',
                    labelStyle: TextStyle(color: Colors.grey.shade600),
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                    prefixIcon: const Icon(Icons.wc_outlined, color: Colors.purple),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  hint: const Text('اختر الجنس', style: TextStyle(color: Colors.grey, fontSize: 14)),
                  icon: const Icon(Icons.keyboard_arrow_down, color: Colors.grey),
                  value: _selectedGender,
                  items: const [
                    DropdownMenuItem(value: 'ذكر', child: Text('ذكر')),
                    DropdownMenuItem(value: 'أنثى', child: Text('أنثى')),
                    DropdownMenuItem(value: 'غير محدد', child: Text('غير محدد')),
                  ],
                  onChanged: (val) {
                    setState(() => _selectedGender = val);
                  },
                  validator: (val) => InputValidators.validateRequired(val, 'الجنس'),
                ),
              ),
              const SizedBox(height: 16),
              // Blood Type Dropdown
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    labelText: 'فصيلة الدم (اختياري)',
                    labelStyle: TextStyle(color: Colors.grey.shade600),
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                    prefixIcon: const Icon(Icons.bloodtype_outlined, color: Colors.redAccent),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  hint: const Text('اختر فصيلة الدم', style: TextStyle(color: Colors.grey, fontSize: 14)),
                  icon: const Icon(Icons.keyboard_arrow_down, color: Colors.grey),
                  value: _selectedBloodType,
                  items: ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-']
                      .map((type) => DropdownMenuItem(value: type, child: Text(type)))
                      .toList(),
                  onChanged: (val) {
                    setState(() => _selectedBloodType = val);
                  },
                ),
              ),
              const SizedBox(height: 16),
              // Chronic Conditions
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('الأمراض المزمنة (إن وجدت):', style: TextStyle(color: Colors.grey.shade700, fontWeight: FontWeight.bold)),
                    CheckboxListTile(
                      title: const Text('السكري'),
                      value: _hasDiabetes,
                      dense: true,
                      controlAffinity: ListTileControlAffinity.leading,
                      contentPadding: EdgeInsets.zero,
                      onChanged: (val) => setState(() => _hasDiabetes = val ?? false),
                    ),
                    CheckboxListTile(
                      title: const Text('ضغط الدم'),
                      value: _hasHypertension,
                      dense: true,
                      controlAffinity: ListTileControlAffinity.leading,
                      contentPadding: EdgeInsets.zero,
                      onChanged: (val) => setState(() => _hasHypertension = val ?? false),
                    ),
                    CheckboxListTile(
                      title: const Text('أخرى'),
                      value: _hasOtherConditions,
                      dense: true,
                      controlAffinity: ListTileControlAffinity.leading,
                      contentPadding: EdgeInsets.zero,
                      onChanged: (val) => setState(() => _hasOtherConditions = val ?? false),
                    ),
                    if (_hasOtherConditions)
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0, right: 12, bottom: 8.0),
                        child: TextFormField(
                          controller: _otherConditionsController,
                          decoration: InputDecoration(
                            hintText: 'يرجى تحديد الأمراض الأخرى',
                            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          ),
                          validator: (val) {
                            if (_hasOtherConditions && (val == null || val.trim().isEmpty)) {
                              return 'يرجى تحديد الأمراض الأخرى';
                            }
                            return null;
                          },
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Relationship Dropdown
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    labelText: 'العلاقة *',
                    labelStyle: TextStyle(color: Colors.grey.shade600),
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                    prefixIcon:
                        const Icon(Icons.people_outline, color: Colors.orange),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                  ),
                  hint: const Text('اختر العلاقة',
                      style: TextStyle(color: Colors.grey, fontSize: 14)),
                  icon:
                      const Icon(Icons.keyboard_arrow_down, color: Colors.grey),
                  items: const [
                    DropdownMenuItem(value: 'شخصي', child: Text('شخصي')),
                    DropdownMenuItem(value: 'ابني', child: Text('ابني')),
                    DropdownMenuItem(value: 'زوجتي', child: Text('زوجتي')),
                    DropdownMenuItem(value: 'أخرى', child: Text('أخرى')),
                  ],
                  onChanged: (val) {
                    setState(() => _selectedRelationship = val);
                  },
                  validator: (val) =>
                      InputValidators.validateRequired(val, 'العلاقة'),
                ),
              ),
              const SizedBox(height: 24),
              // Consent Checkbox
              FormField<bool>(
                validator: (val) {
                  if (!_consentGiven) return 'يجب الموافقة على معالجة البيانات';
                  return null;
                },
                builder: (state) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            height: 24,
                            width: 24,
                            child: Checkbox(
                              value: _consentGiven,
                              onChanged: (val) {
                                setState(() => _consentGiven = val ?? false);
                                state.didChange(val);
                                // Trigger validation to clear error when checked
                                if (val == true) {
                                  _formKey.currentState?.validate();
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => _showConsentPopup(context),
                              child: const Text(
                                'أوافق على معالجة البيانات الصحية الحساسة (اضغط للتفاصيل) *',
                                style: TextStyle(
                                  color: AppTheme.azureBlue,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (state.hasError)
                        Padding(
                          padding: const EdgeInsets.only(right: 32, top: 4),
                          child: Text(state.errorText!, style: const TextStyle(color: Colors.red, fontSize: 12)),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 32),
              // Image Picker
              Row(
                children: [
                  Expanded(child: Divider(color: Colors.grey.shade300)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: Text(
                      'اختيار الصورة (اختياري)',
                      style:
                          TextStyle(color: Colors.grey.shade500, fontSize: 14),
                    ),
                  ),
                  Expanded(child: Divider(color: Colors.grey.shade300)),
                ],
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: _showImageSourceDialog,
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: Colors.grey.shade100,
                      backgroundImage: _profileImage != null ? FileImage(_profileImage!) : null,
                      child: _profileImage == null
                          ? const Icon(Icons.person, size: 50, color: Colors.grey)
                          : null,
                    ),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: AppTheme.azureBlue,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.camera_alt, color: Colors.white, size: 18),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 48),
              // Save Button
              ElevatedButton(
                onPressed: _isLoading
                    ? null
                    : () async {
                        if (_formKey.currentState!.validate()) {
                          _formKey.currentState!.save();
                          await _saveProfileToFirebase(context);
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B9B42),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                        'حفظ',
                        style: Theme.of(context).textTheme.displayLarge?.copyWith(
                              color: Colors.white,
                              fontSize: 18,
                            ),
                      ),
              ),
              const SizedBox(height: 16),
              // Cancel Button
              OutlinedButton(
                onPressed: () => context.pop(),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 54),
                  side: BorderSide(color: Colors.grey.shade300),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'إلغاء',
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                            color: Colors.red,
                            fontSize: 18,
                          ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.close, color: Colors.red, size: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSuccessPopup(BuildContext screenContext) {
    showDialog(
      context: screenContext,
      barrierDismissible: false,
      barrierColor: Colors.black12,
      builder: (dialogContext) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Colors.green, width: 2),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check, color: Colors.white, size: 30),
                ),
                const SizedBox(height: 16),
                Text(
                  'تم إنشاء وملف المريض بنجاح!',
                  style: Theme.of(dialogContext)
                      .textTheme
                      .displayLarge
                      ?.copyWith(fontSize: 18),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(dialogContext); // close dialog
                    if (screenContext.mounted) {
                      screenContext.pop(); // go back from screen
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1B9B42),
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Text('انتقال إلى الملف',
                          style: TextStyle(color: Colors.white, fontSize: 16)),
                      SizedBox(width: 8),
                      Icon(Icons.arrow_forward, color: Colors.white, size: 18),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _saveProfileToFirebase(BuildContext context) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final authProvider = context.read<AuthProvider>();
      final profileProvider = context.read<ProfileProvider>();
      final uid = authProvider.currentUser?.id;

      if (uid == null) {
        throw Exception('User is not authenticated');
      }

      final String relationship = _selectedRelationship ?? 'أخرى';
      final String profileId = 'prof_${DateTime.now().millisecondsSinceEpoch}';

      final newProfile = ProfileModel(
        id: profileId,
        userId: uid,
        name: _patientNameController.text.trim(),
        relationship: relationship,
        isMain: false,
        gender: _selectedGender ?? 'غير محدد',
        birthDate: _selectedDate ?? DateTime.now(),
        height: 0.0,
        weight: 0.0,
        bloodType: _selectedBloodType ?? '',
        hasDiabetes: _hasDiabetes,
        hasHypertension: _hasHypertension,
        hasOtherConditions: _hasOtherConditions,
      );

      // 1. Create the profile in Firestore first
      await profileProvider.createProfile(newProfile);

      // 2. If an image was picked, upload it and update the profile
      if (_profileImage != null) {
        await profileProvider.updateProfilePhoto(profileId, _profileImage!);
      }

      if (context.mounted) {
        _showSuccessPopup(context);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('حدث خطأ أثناء الحفظ: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}
