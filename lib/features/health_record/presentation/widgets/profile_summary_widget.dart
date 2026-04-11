import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/safe_image_provider.dart';
import '../../../../core/providers/profile_provider.dart';

class ProfileSummaryWidget extends StatelessWidget {
  const ProfileSummaryWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>().currentProfile;
    if (profile == null) return const SizedBox.shrink();

    final age = DateTime.now().year - profile.birthDate.year;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).dividerColor.withValues(alpha: 0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppTheme.azureBlue.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: CircleAvatar(
                  backgroundColor: Colors.transparent,
                  backgroundImage: SafeImage.avatarImage(profile.photoUrl),
                  child: profile.photoUrl == null || SafeImage.avatarImage(profile.photoUrl) == null
                      ? const Icon(Icons.person,
                          color: AppTheme.azureBlue, size: 30)
                      : null,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.name,
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                            fontSize: 18,
                            height: 1.2,
                          ),
                      softWrap: true,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${(profile.gender.toLowerCase() == 'male' || profile.gender == 'ذكر') ? 'ذكر' : 'أنثى'} • $age سنة • ${profile.bloodType}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: () => context.push('/share_center'),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.azureBlue.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.share, color: AppTheme.azureBlue, size: 20),
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildInfoItem(context, 'الطول', '${profile.height} سم', Icons.height),
              _buildInfoItem(context, 'الوزن', '${profile.weight} كجم', Icons.monitor_weight_outlined),
              _buildInfoItem(context, 'فصيلة الدم', profile.bloodType, Icons.bloodtype),
            ],
          ),
          if (profile.hasDiabetes || profile.hasHypertension) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.softCrimson.withOpacity(0.05),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: AppTheme.softCrimson, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'أمراض مزمنة: ',
                    style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.softCrimson.withOpacity(0.8), fontSize: 13),
                  ),
                  if (profile.hasDiabetes)
                    const Padding(
                      padding: EdgeInsets.only(left: 8.0),
                      child: Chip(
                        label: Text('سكري', style: TextStyle(fontSize: 11, color: Colors.white)),
                        backgroundColor: AppTheme.softCrimson,
                        padding: EdgeInsets.zero,
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  if (profile.hasHypertension)
                    const Padding(
                      padding: EdgeInsets.only(left: 8.0),
                      child: Chip(
                        label: Text('ضغط', style: TextStyle(fontSize: 11, color: Colors.white)),
                        backgroundColor: AppTheme.softCrimson,
                        padding: EdgeInsets.zero,
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoItem(BuildContext context, String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.onSurfaceVariant, size: 18),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        Text(label, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 11)),
      ],
    );
  }

}
