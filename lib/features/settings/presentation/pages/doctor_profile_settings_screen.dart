import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/main_app_bar.dart';
import '../../../../core/utils/input_validators.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../../core/utils/safe_image_provider.dart';
import '../../../models/user_model.dart';
import '../../../models/user_repository.dart';

/// Allows a doctor to view and edit their profile information.
///
/// All data is read from and written to [UserModel] — per Ironclad Rule 1,
/// doctors have NO separate DoctorProfile table. All doctor metadata lives
/// directly on the User document in Firestore.
class DoctorProfileSettingsScreen extends StatefulWidget {
  const DoctorProfileSettingsScreen({super.key});

  @override
  State<DoctorProfileSettingsScreen> createState() =>
      _DoctorProfileSettingsScreenState();
}

class _DoctorProfileSettingsScreenState
    extends State<DoctorProfileSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _userRepository = UserRepository();
  bool _isEditing = false;
  bool _isSaving = false;

  // Controllers — pre-populated from real UserModel in initState
  late final TextEditingController _nameController;
  late final TextEditingController _licenseController;
  late final TextEditingController _specializationController;
  late final TextEditingController _phoneController;
  late final TextEditingController _workplaceController;
  late final TextEditingController _experienceController;
  late final TextEditingController _addressController;
  late final TextEditingController _workingHoursController;
  late final TextEditingController _bioController;
  late final TextEditingController _contactLinksController;

  File? _profileImage;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    // Read real doctor data from the currently authenticated UserModel
    final user = context.read<AuthProvider>().currentUser;
    _nameController = TextEditingController(text: user?.name ?? '');
    _licenseController = TextEditingController(text: user?.licenseNumber ?? '');
    _specializationController =
        TextEditingController(text: user?.specialization ?? '');
    _phoneController = TextEditingController(text: user?.phone ?? '');
    _workplaceController = TextEditingController(text: user?.workplace ?? '');
    _experienceController = TextEditingController(
        text: user?.experienceYears?.toString() ?? '');
    _addressController = TextEditingController(text: user?.workAddress ?? '');
    _workingHoursController =
        TextEditingController(text: user?.workingHours ?? '');
    _bioController = TextEditingController(text: user?.bio ?? '');
    _contactLinksController =
        TextEditingController(text: user?.contactLinks ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _licenseController.dispose();
    _specializationController.dispose();
    _phoneController.dispose();
    _workplaceController.dispose();
    _experienceController.dispose();
    _addressController.dispose();
    _workingHoursController.dispose();
    _bioController.dispose();
    _contactLinksController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image =
          await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        setState(() => _profileImage = File(image.path));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('حدث خطأ أثناء اختيار الصورة')),
        );
      }
    }
  }

  /// Saves updated doctor data directly to Firestore via [UserRepository].
  /// Updates [AuthProvider._currentUser] so other screens reflect changes instantly.
  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final authProvider = context.read<AuthProvider>();
      final currentUser = authProvider.currentUser;
      if (currentUser == null) throw Exception('المستخدم غير موجود في الجلسة');

      // Build updated UserModel with new doctor fields — no DoctorProfile created
      UserModel updatedUser = currentUser.copyWith(
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        specialization: _specializationController.text.trim(),
        licenseNumber: _licenseController.text.trim(),
        workplace: _workplaceController.text.trim(),
        experienceYears: int.tryParse(_experienceController.text.trim()),
        workAddress: _addressController.text.trim(),
        workingHours: _workingHoursController.text.trim(),
        bio: _bioController.text.trim(),
        contactLinks: _contactLinksController.text.trim(),
        updatedAt: DateTime.now(),
      );

      // Handle profile image upload if changed
      if (_profileImage != null) {
        final success = await authProvider.updateUserPhoto(_profileImage!);
        if (!success) {
          throw Exception('فشل رفع الصورة الشخصية');
        }
        // Use the freshly updated user from provider which now has the new photoUrl
        updatedUser = authProvider.currentUser!.copyWith(
          name: _nameController.text.trim(),
          phone: _phoneController.text.trim(),
          specialization: _specializationController.text.trim(),
          licenseNumber: _licenseController.text.trim(),
          workplace: _workplaceController.text.trim(),
          experienceYears: int.tryParse(_experienceController.text.trim()),
          workAddress: _addressController.text.trim(),
          workingHours: _workingHoursController.text.trim(),
          bio: _bioController.text.trim(),
          contactLinks: _contactLinksController.text.trim(),
          updatedAt: DateTime.now(),
        );
      }

      // Write to Firestore users/ collection
      await _userRepository.updateUser(updatedUser);

      // Refresh AuthProvider so the rest of the app sees the new data
      await authProvider.refreshCurrentUser();

      AppLogger.info('Doctor profile saved for user: ${currentUser.id}');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ تم حفظ بيانات الملف الشخصي بنجاح')),
        );
        setState(() => _isEditing = false);
      }
    } catch (e, stack) {
      AppLogger.error('Failed to save doctor profile', e, stack);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ فشل الحفظ: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _confirmDeleteAccount() {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('حذف الحساب',
            style: TextStyle(color: AppTheme.softCrimson)),
        content: const Text(
            'هل أنت متأكد أنك تريد حذف حساب الطبيب الخاص بك نهائياً؟ '
            'هذا الإجراء سيؤدي إلى مسح جميع بياناتك من Firebase.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('إلغاء', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.softCrimson,
                foregroundColor: Colors.white),
            onPressed: () async {
              Navigator.pop(dialogCtx);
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
        const SnackBar(content: Text('جاري حذف الحساب...')),
      );
    }

    try {
      final success = await context.read<AuthProvider>().deleteAccount(password: password);
      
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
    final user = context.watch<AuthProvider>().currentUser;

    return Scaffold(
      appBar: MainAppBar(
        title: 'إعدادات الملف الشخصي (طبيب)',
        additionalActions: [
          if (!_isEditing)
            IconButton(
              icon: const Icon(Icons.edit),
              tooltip: 'تعديل البيانات',
              onPressed: () => setState(() => _isEditing = true),
            ),
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.close),
              tooltip: 'إلغاء التعديل',
              onPressed: () {
                setState(() => _isEditing = false);
                // Re-populate from current user to discard unsaved changes
                final u = context.read<AuthProvider>().currentUser;
                _nameController.text = u?.name ?? '';
                _phoneController.text = u?.phone ?? '';
                _specializationController.text = u?.specialization ?? '';
                _licenseController.text = u?.licenseNumber ?? '';
                _workplaceController.text = u?.workplace ?? '';
                _experienceController.text =
                    u?.experienceYears?.toString() ?? '';
                _addressController.text = u?.workAddress ?? '';
                _workingHoursController.text = u?.workingHours ?? '';
                _bioController.text = u?.bio ?? '';
                _contactLinksController.text = u?.contactLinks ?? '';
              },
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Avatar ─────────────────────────────────────────────────────
              Center(
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor:
                          AppTheme.emeraldGreen.withValues(alpha: 0.1),
                      backgroundImage: _profileImage != null
                          ? FileImage(_profileImage!)
                          : SafeImage.avatarImage(user?.photoUrl),
                      child: (_profileImage == null && SafeImage.avatarImage(user?.photoUrl) == null)
                          ? const Icon(Icons.medical_services,
                              size: 50, color: AppTheme.emeraldGreen)
                          : null,
                    ),
                    if (_isEditing)
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: AppTheme.emeraldGreen,
                        child: IconButton(
                          icon: const Icon(Icons.camera_alt,
                              size: 16, color: Colors.white),
                          onPressed: _pickImage,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  user?.name ?? '',
                  style: Theme.of(context)
                      .textTheme
                      .displayLarge
                      ?.copyWith(fontSize: 20, color: AppTheme.emeraldGreen),
                ),
              ),
              Center(
                child: Text(
                  user?.specialization ?? 'ممارس عام',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              const SizedBox(height: 24),

              // ── Required Info ───────────────────────────────────────────────
              Text('المعلومات الأساسية (مطلوب)',
                  style: Theme.of(context)
                      .textTheme
                      .displayLarge
                      ?.copyWith(fontSize: 18)),
              const SizedBox(height: 16),
              _buildTextField('الاسم الكامل', _nameController, Icons.person,
                  validator: (v) =>
                      InputValidators.validateRequired(v, 'الاسم الكامل')),
              _buildTextField('رقم الرخصة الطبية', _licenseController,
                  Icons.badge,
                  validator: (v) =>
                      InputValidators.validateRequired(v, 'رقم الرخصة')),
              _buildTextField(
                  'التخصص', _specializationController, Icons.local_hospital,
                  validator: (v) =>
                      InputValidators.validateRequired(v, 'التخصص')),
              _buildTextField('رقم الهاتف', _phoneController, Icons.phone,
                  keyboardType: TextInputType.phone,
                  validator: InputValidators.validatePhone),

              const Divider(height: 32),

              // ── Professional Info ───────────────────────────────────────────
              Text('المعلومات المهنية (موصى به)',
                  style: Theme.of(context)
                      .textTheme
                      .displayLarge
                      ?.copyWith(fontSize: 18)),
              const SizedBox(height: 16),
              _buildTextField('مقر العمل (مستشفى/عيادة)', _workplaceController,
                  Icons.business),
              _buildTextField('سنوات الخبرة', _experienceController,
                  Icons.timeline,
                  keyboardType: TextInputType.number),
              _buildTextField(
                  'المدينة / العنوان', _addressController, Icons.location_on),
              _buildTextField(
                  'ساعات العمل', _workingHoursController, Icons.access_time),

              const Divider(height: 32),

              // ── Optional Info ───────────────────────────────────────────────
              Text('معلومات إضافية (اختياري)',
                  style: Theme.of(context)
                      .textTheme
                      .displayLarge
                      ?.copyWith(fontSize: 18)),
              const SizedBox(height: 16),
              _buildTextField('نبذة قصيرة (Bio)', _bioController,
                  Icons.info_outline,
                  maxLines: 3),
              _buildTextField(
                  'روابط التواصل', _contactLinksController, Icons.link),

              const SizedBox(height: 32),

              // ── Save Button (only in edit mode) ─────────────────────────────
              if (_isEditing)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.emeraldGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16)),
                    onPressed: _isSaving ? null : _saveChanges,
                    child: _isSaving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2),
                          )
                        : const Text('حفظ التغييرات',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),

              const SizedBox(height: 16),

              // ── Delete Account ──────────────────────────────────────────────
              if (!_isEditing)
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: _confirmDeleteAccount,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.softCrimson,
                      side: const BorderSide(color: AppTheme.softCrimson),
                      padding: const EdgeInsets.symmetric(vertical: 14),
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
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextFormField(
        controller: controller,
        enabled: _isEditing,
        maxLines: maxLines,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: AppTheme.subtitleColor),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
                BorderSide(color: Colors.grey.withValues(alpha: 0.3)),
          ),
          filled: !_isEditing,
          fillColor: _isEditing
              ? AppTheme.pureWhite
              : Colors.grey.withValues(alpha: 0.05),
        ),
        validator: validator,
      ),
    );
  }
}
