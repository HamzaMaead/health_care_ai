import 'dart:io';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/safe_image_provider.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/profile_provider.dart';
import '../../../../features/models/profile_model.dart';

class ProfilesScreen extends StatelessWidget {
  const ProfilesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFC),
      appBar: AppBar(
        backgroundColor: AppTheme.azureBlue,
        elevation: 0,
        title: Text(
          'إدارة الملفات الصحية',
          style: Theme.of(
            context,
          ).textTheme.displayLarge?.copyWith(color: Colors.white, fontSize: 20),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_forward, color: Colors.white),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/');
            }
          },
        ),
      ),
      body: Consumer<ProfileProvider>(
        builder: (context, profileProvider, _) {
          final profiles = profileProvider.profiles;

          return Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.only(
                  left: 16.0,
                  right: 16.0,
                  top: 16.0,
                  bottom: 80.0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildPurposeCard(context),
                    const SizedBox(height: 16),
                    _buildDividerSection(context),
                    const SizedBox(height: 16),

                    if (profileProvider.isLoading)
                      const Center(child: CircularProgressIndicator())
                    else if (profiles.isEmpty)
                      _buildEmptyState(context)
                    else
                      ...profiles.map(
                        (profile) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _buildProfileCard(
                            context,
                            profile: profile,
                            profileProvider: profileProvider,
                          ),
                        ),
                      ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
              Positioned(
                left: 16,
                right: 16,
                bottom: 16,
                child: ElevatedButton(
                  onPressed: () => context.push('/add_profile'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.azureBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.add, size: 24, color: Colors.white),
                      const SizedBox(width: 8),
                      Text(
                        'إنشاء ملف جديد',
                        style: Theme.of(context).textTheme.displayLarge
                            ?.copyWith(fontSize: 18, color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Column(
          children: [
            const Icon(Icons.person_add_outlined, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              'لا توجد ملفات صحية بعد',
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: Colors.grey),
            ),
            const SizedBox(height: 8),
            Text(
              'اضغط على "إنشاء ملف جديد" لإضافة ملفك الشخصي',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPurposeCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFEDF4FA),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'الغرض:',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppTheme.azureBlue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'للمستخدم بإدارة والتبديل بين الملفات الصحية لأفراد العائلة (أو ملفه الشخصي).',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.black87,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 40),
            ],
          ),
          Positioned(
            left: -10,
            top: -10,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
              ),
              child: const Icon(
                Icons.track_changes,
                color: Colors.red,
                size: 24,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDividerSection(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(color: Colors.grey)),
        const SizedBox(width: 8),
        Text(
          'قائمة الملفات الصحية',
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(width: 8),
        const Icon(Icons.article_outlined, color: AppTheme.azureBlue, size: 20),
        const SizedBox(width: 8),
        const Expanded(child: Divider(color: Colors.grey)),
      ],
    );
  }

  Color _getRelationshipColor(String relationship) {
    switch (relationship) {
      case 'شخصي':
      case 'أنا':
        return AppTheme.azureBlue;
      case 'ابن':
      case 'ابنة':
        return Colors.green;
      case 'زوج':
      case 'زوجة':
        return Colors.orange;
      case 'أب':
      case 'أم':
        return Colors.purple;
      default:
        return AppTheme.subtitleColor;
    }
  }

  IconData _getRelationshipIcon(String relationship, String gender) {
    if (relationship == 'شخصي' || relationship == 'أنا') {
      return gender == 'أنثى' ? Icons.woman : Icons.person;
    }
    switch (relationship) {
      case 'ابن':
        return Icons.child_care;
      case 'ابنة':
        return Icons.child_care;
      case 'زوجة':
      case 'أم':
        return Icons.woman;
      default:
        return Icons.person;
    }
  }

  Widget _buildProfileCard(
    BuildContext context, {
    required ProfileModel profile,
    required ProfileProvider profileProvider,
  }) {
    final isActive = profileProvider.currentProfile?.id == profile.id;
    final relationshipColor = _getRelationshipColor(profile.relationship);
    final icon = _getRelationshipIcon(profile.relationship, profile.gender);

    // Calculate age from birthDate
    final age = DateTime.now().year - profile.birthDate.year;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isActive ? AppTheme.azureBlue : Colors.grey.shade200,
          width: isActive ? 2 : 1,
        ),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: relationshipColor.withValues(alpha: 0.1),
                backgroundImage: SafeImage.avatarImage(profile.photoUrl),
                child: profile.photoUrl == null || SafeImage.avatarImage(profile.photoUrl) == null
                    ? Icon(icon, color: relationshipColor, size: 30)
                    : null,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            profile.name,
                            style: Theme.of(context).textTheme.displayLarge
                                ?.copyWith(fontSize: 16, color: Colors.black),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                        if (isActive) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.azureBlue.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              'نشط',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppTheme.azureBlue,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          'العلاقة: ',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        Text(
                          profile.relationship,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: relationshipColor,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '$age سنة',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: Colors.grey),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: AppTheme.azureBlue,
                size: 24,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    _confirmDelete(context, profile, profileProvider);
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: BorderSide(color: Colors.red.shade300),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.delete_outline, size: 20),
                      SizedBox(width: 8),
                      Text('حذف'),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    profileProvider.switchProfile(profile.id);
                    context.go('/');
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('تم التبديل إلى ملف ${profile.name}'),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isActive
                        ? Colors.grey.shade300
                        : AppTheme.azureBlue,
                    foregroundColor: isActive ? Colors.grey : Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        isActive ? Icons.check_circle : Icons.swap_horiz,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(isActive ? 'الملف النشط' : 'تفعيل'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _confirmDelete(
    BuildContext context,
    ProfileModel profile,
    ProfileProvider provider,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: Text(
          'هل أنت متأكد من حذف ملف "${profile.name}"؟ لا يمكن التراجع عن هذا الإجراء.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await provider.deleteProfile(profile.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('تم حذف ملف "${profile.name}"')),
                );
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }
}
