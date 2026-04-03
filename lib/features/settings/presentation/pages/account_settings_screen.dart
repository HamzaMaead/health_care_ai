import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/main_app_bar.dart';
import '../../../../core/utils/input_validators.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/profile_provider.dart';
import '../../../../core/providers/auth_provider.dart';

class AccountSettingsScreen extends StatefulWidget {
  const AccountSettingsScreen({super.key});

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

  File? _profileImage;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final profile = context.read<ProfileProvider>().currentProfile;
      final user = context.read<AuthProvider>().currentUser;
      
      if (mounted) {
        setState(() {
          if (profile != null) {
            _nameController.text = profile.name;
            _dobController.text = "${profile.birthDate.year}-${profile.birthDate.month.toString().padLeft(2, '0')}-${profile.birthDate.day.toString().padLeft(2, '0')}";
            _selectedGender = profile.gender;
            _selectedBloodType = profile.bloodType;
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
    super.dispose();
  }

  void _toggleEdit() {
    setState(() {
      if (_isEditing) {
        if (!_formKey.currentState!.validate()) return;
        // Save action
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم حفظ تغييرات الحساب بنجاح')),
        );
      }
      _isEditing = !_isEditing;
    });
  }

  void _confirmDeleteAccount() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف الحساب', style: TextStyle(color: AppTheme.softCrimson)),
        content: const Text('هل أنت متأكد أنك تريد حذف حسابك نهائياً؟ لا يمكن التراجع عن هذا الإجراء.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.softCrimson),
            onPressed: () {
              Navigator.pop(context);
              // Handle deletion logic
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم حذف الحساب بنجاح')),
              );
            },
            child: const Text('حذف الحساب'),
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
                    backgroundImage: _profileImage != null ? FileImage(_profileImage!) : null,
                    child: _profileImage == null ? const Icon(Icons.person, size: 60, color: AppTheme.azureBlue) : null,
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
            _buildTextField('جهة اتصال الطوارئ (الاسم)', _emgNameController, Icons.contact_emergency),
            _buildTextField('جهة اتصال الطوارئ (رقم الهاتف)', _emgPhoneController, Icons.phone, isPhone: true),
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
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextFormField(
        controller: controller,
        enabled: _isEditing,
        keyboardType: isEmail ? TextInputType.emailAddress : (isPhone ? TextInputType.phone : TextInputType.text),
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
