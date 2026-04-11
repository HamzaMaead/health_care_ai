import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/main_app_bar.dart';
import '../../../../core/utils/input_validators.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/profile_provider.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/utils/safe_image_provider.dart';
import '../../../models/profile_model.dart';

class AccountSettingsScreen extends StatefulWidget {
  final bool isFirstTime;
  const AccountSettingsScreen({super.key, this.isFirstTime = false});

  @override
  State<AccountSettingsScreen> createState() => _AccountSettingsScreenState();
}

class _AccountSettingsScreenState extends State<AccountSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isEditing = false;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _nationalIdController = TextEditingController(text: '123456789');

  final TextEditingController _addressController = TextEditingController(text: 'صنعاء، اليمن');
  final TextEditingController _emgNameController = TextEditingController(text: 'محمد خالد');
  final TextEditingController _emgPhoneController = TextEditingController(text: '+967771111111');

  String _selectedGender = 'غير محدد';
  String _selectedBloodType = 'غير محدد';

  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  bool _hasDiabetes = false;
  bool _hasHypertension = false;
  bool _hasOtherConditions = false;

  File? _profileImage;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    if (widget.isFirstTime) {
      _isEditing = true;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.isFirstTime && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('مرحباً بك! يرجى إكمال ملفك الشخصي للمتابعة.'),
            backgroundColor: AppTheme.azureBlue,
            duration: Duration(seconds: 5),
          ),
        );
      }
      final profile = context.read<ProfileProvider>().currentProfile;
      final user = context.read<AuthProvider>().currentUser;
      
      if (mounted) {
        setState(() {
          if (profile != null) {
            _nameController.text = profile.name;
            _dobController.text = "${profile.birthDate.year}-${profile.birthDate.month.toString().padLeft(2, '0')}-${profile.birthDate.day.toString().padLeft(2, '0')}";
            _selectedGender = profile.gender;
            _selectedBloodType = profile.bloodType;
            _heightController.text = profile.height.toString();
            _weightController.text = profile.weight.toString();
            _hasDiabetes = profile.hasDiabetes;
            _hasHypertension = profile.hasHypertension;
            _hasOtherConditions = profile.hasOtherConditions;
            _nationalIdController.text = profile.nationalId;
            _addressController.text = profile.address;
            _emgNameController.text = profile.emergencyName;
            _emgPhoneController.text = profile.emergencyPhone;
          }
          if (user != null) {
            _emailController.text = user.email;
            _phoneController.text = user.phone;
          }
        });
      }
    });
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        setState(() {
          _profileImage = File(image.path);
        });
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('حدث خطأ أثناء اختيار الصورة')),
        );
      }
    }
  }

  Future<void> _selectDateOfBirth() async {
    DateTime initialDate = DateTime.tryParse(_dobController.text) ?? DateTime(1995, 5, 10);
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _dobController.text = "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _dobController.dispose();
    _nationalIdController.dispose();
    _addressController.dispose();
    _emgNameController.dispose();
    _emgPhoneController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  void _toggleEdit() async {
    if (_isEditing) {
      if (!_formKey.currentState!.validate()) return;
      
      final profileProvider = context.read<ProfileProvider>();
      final profile = profileProvider.currentProfile;
      
      if (profile != null) {
        // Handle profile image upload if changed
        String? photoUrl = profile.photoUrl;
        if (_profileImage != null) {
          final success = await profileProvider.updateProfilePhoto(profile.id, _profileImage!);
          if (success) {
            photoUrl = profileProvider.currentProfile?.photoUrl;
          } else {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('فشل رفع الصورة الشخصية')),
              );
            }
          }
        }

        final updatedProfile = ProfileModel(
          id: profile.id,
          userId: profile.userId,
          name: _nameController.text,
          relationship: profile.relationship,
          isMain: profile.isMain,
          gender: _selectedGender,
          birthDate: DateTime.tryParse(_dobController.text) ?? profile.birthDate,
          height: double.tryParse(_heightController.text) ?? profile.height,
          weight: double.tryParse(_weightController.text) ?? profile.weight,
          bloodType: _selectedBloodType,
          hasDiabetes: _hasDiabetes,
          hasHypertension: _hasHypertension,
          hasOtherConditions: _hasOtherConditions,
          nationalId: _nationalIdController.text,
          address: _addressController.text,
          emergencyName: _emgNameController.text,
          emergencyPhone: _emgPhoneController.text,
          photoUrl: photoUrl,
        );

        try {
          await profileProvider.updateProfile(updatedProfile);
          
          // Mark as complete in UserModel/Firestore if this was the first-time flow
          if (widget.isFirstTime) {
            await context.read<AuthProvider>().setProfileComplete();
          }

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('تم حفظ تغييرات الحساب بنجاح')),
            );
            if (widget.isFirstTime) {
              context.go('/');
            }
          }
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('فشل الحفظ: $e')),
            );
          }
          return; // Stay in editing mode if failed
        }
      }
    }
    
    setState(() {
      _isEditing = !_isEditing;
    });
  }

  void _confirmDeleteAccount() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف الحساب', style: TextStyle(color: AppTheme.softCrimson)),
        content: const Text('هل أنت متأكد أنك تريد حذف حسابك نهائياً؟ لا يمكن التراجع عن هذا الإجراء.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.softCrimson),
            onPressed: () async {
              Navigator.pop(dialogContext); // Close dialog
              _performDelete();
            },
            child: const Text('حذف الحساب'),
          ),
        ],
      ),
    );
  }

  Future<void> _performDelete({String? password}) async {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('جاري حذف الحساب...'),
          duration: Duration(seconds: 2),
        ),
      );
    }

    try {
      final authProvider = context.read<AuthProvider>();
      final success = await authProvider.deleteAccount(password: password);
      
      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('تم حذف الحساب بنجاح')),
          );
          context.go('/welcome');
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('فشل حذف الحساب. يرجى المحاولة لاحقاً.')),
          );
        }
      }
    } catch (e) {
      if (e is FirebaseAuthException && e.code == 'requires-recent-login') {
        if (mounted) _showReauthDialog();
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('حدث خطأ: ${e.toString()}')),
          );
        }
      }
    }
  }

  void _showReauthDialog() {
    final passwordController = TextEditingController();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('تأكيد الهوية'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('لحماية حسابك، يرجى إدخال كلمة المرور للمتابعة في عملية الحذف.'),
            const SizedBox(height: 16),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'كلمة المرور',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () {
              final pwd = passwordController.text.trim();
              if (pwd.isNotEmpty) {
                Navigator.pop(ctx);
                _performDelete(password: pwd);
              }
            },
            child: const Text('تأكيد والحذف'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MainAppBar(
        title: 'إعدادات الحساب',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
            Center(
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: AppTheme.azureBlue.withValues(alpha: 0.1),
                    backgroundImage: _profileImage != null
                        ? FileImage(_profileImage!)
                        : SafeImage.avatarImage(context.read<ProfileProvider>().currentProfile?.photoUrl),
                    child: (_profileImage == null && SafeImage.avatarImage(context.read<ProfileProvider>().currentProfile?.photoUrl) == null)
                        ? const Icon(Icons.person, size: 60, color: AppTheme.azureBlue)
                        : null,
                  ),
                  if (_isEditing)
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: AppTheme.azureBlue,
                      child: IconButton(
                        icon: const Icon(Icons.camera_alt, size: 16, color: AppTheme.pureWhite),
                        onPressed: _pickImage,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _buildTextField('الاسم الكامل', _nameController, Icons.person),
            _buildTextField('البريد الإلكتروني', _emailController, Icons.email, isEmail: true),
            _buildTextField('رقم الهاتف', _phoneController, Icons.phone, isPhone: true),
            _buildDateField('تاريخ الميلاد', _dobController, Icons.calendar_today, _selectDateOfBirth),
            _buildDropdown('الجنس', _selectedGender, ['ذكر', 'أنثى', 'غير محدد'], Icons.wc, (val) => setState(() => _selectedGender = val!)),
            _buildTextField('الرقم الوطني', _nationalIdController, Icons.badge),
            _buildTextField('العنوان', _addressController, Icons.location_on),
            _buildDropdown('فصيلة الدم', _selectedBloodType, ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-', 'غير محدد'], Icons.bloodtype, (val) => setState(() => _selectedBloodType = val!)),
            
            const Divider(height: 32),
            Align(alignment: Alignment.centerRight, child: Text('البيانات الحيوية', style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 18))),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildTextField('الطول (سم)', _heightController, Icons.height, isNumber: true)),
                const SizedBox(width: 16),
                Expanded(child: _buildTextField('الوزن (كجم)', _weightController, Icons.monitor_weight_outlined, isNumber: true)),
              ],
            ),

            const Divider(height: 32),
            Align(alignment: Alignment.centerRight, child: Text('الحالة الصحية', style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 18))),
            const SizedBox(height: 12),
            _buildSwitchTile('يعاني من السكري', _hasDiabetes, (val) => setState(() => _hasDiabetes = val)),
            _buildSwitchTile('يعاني من ضغط الدم', _hasHypertension, (val) => setState(() => _hasHypertension = val)),
            _buildSwitchTile('حالات صحية أخرى', _hasOtherConditions, (val) => setState(() => _hasOtherConditions = val)),

            const Divider(height: 32),
            Align(alignment: Alignment.centerRight, child: Text('جهة اتصال الطوارئ', style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 18))),
            const SizedBox(height: 16),
            _buildTextField('اسم جهة الاتصال', _emgNameController, Icons.contact_emergency),
            _buildTextField('رقم هاتف الطوارئ', _emgPhoneController, Icons.phone, isPhone: true),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _toggleEdit,
                child: Text(_isEditing ? 'حفظ التغييرات' : 'تعديل البيانات'),
              ),
            ),
            const SizedBox(height: 16),
            if (!_isEditing)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: _confirmDeleteAccount,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.softCrimson,
                    side: const BorderSide(color: AppTheme.softCrimson),
                  ),
                  child: const Text('حذف الحساب نهائياً'),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller,
    IconData icon, {
    bool isEmail = false,
    bool isPhone = false,
    bool isNumber = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextFormField(
        controller: controller,
        enabled: _isEditing,
        keyboardType: isEmail 
            ? TextInputType.emailAddress 
            : (isPhone ? TextInputType.phone : (isNumber ? TextInputType.number : TextInputType.text)),
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: AppTheme.subtitleColor),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.3)),
          ),
          filled: !_isEditing,
          fillColor: _isEditing ? AppTheme.pureWhite : Colors.grey.withValues(alpha: 0.05),
        ),
        validator: (val) {
          if (isEmail) return InputValidators.validateEmail(val);
          if (isPhone) return InputValidators.validatePhone(val);
          return InputValidators.validateRequired(val, label);
        },
      ),
    );
  }

  Widget _buildSwitchTile(String label, bool value, ValueChanged<bool> onChanged) {
    return SwitchListTile(
      title: Text(label, style: const TextStyle(fontSize: 16)),
      value: value,
      onChanged: _isEditing ? onChanged : null,
      activeColor: AppTheme.azureBlue,
      contentPadding: EdgeInsets.zero,
    );
  }

  Widget _buildDropdown(String label, String value, List<String> items, IconData icon, ValueChanged<String?> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: DropdownButtonFormField<String>(
        value: value,
        onChanged: _isEditing ? onChanged : null,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: AppTheme.subtitleColor),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.3)),
          ),
          filled: !_isEditing,
          fillColor: _isEditing ? AppTheme.pureWhite : Colors.grey.withValues(alpha: 0.05),
        ),
        items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
        validator: (val) => InputValidators.validateRequired(val, label),
      ),
    );
  }

  Widget _buildDateField(String label, TextEditingController controller, IconData icon, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextFormField(
        controller: controller,
        enabled: _isEditing,
        readOnly: true,
        onTap: _isEditing ? onTap : null,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: AppTheme.subtitleColor),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.3)),
          ),
          filled: !_isEditing,
          fillColor: _isEditing ? AppTheme.pureWhite : Colors.grey.withValues(alpha: 0.05),
        ),
        validator: (val) => InputValidators.validateRequired(val, label),
      ),
    );
  }
}
