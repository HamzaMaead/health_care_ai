import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/main_app_bar.dart';
import '../../../../core/widgets/emergency_floating_button.dart';
import '../../../../core/providers/profile_provider.dart';
import '../../../../core/utils/safe_image_provider.dart';
import '../widgets/profile_summary_widget.dart';
import '../widgets/diagnoses_tab_widget.dart';
import '../widgets/medications_tab_widget.dart';
import '../widgets/allergies_tab_widget.dart';
import '../widgets/vaccinations_tab_widget.dart';
import '../widgets/lab_results_tab_widget.dart';
import '../widgets/imaging_results_tab_widget.dart';
import '../widgets/surgeries_tab_widget.dart';
import '../widgets/visits_tab_widget.dart';
import '../widgets/file_viewer_tab_widget.dart';

import '../../../../core/providers/audit_log_provider.dart';

class HealthRecordScreen extends StatefulWidget {
  const HealthRecordScreen({super.key});

  @override
  State<HealthRecordScreen> createState() => _HealthRecordScreenState();
}

class _HealthRecordScreenState extends State<HealthRecordScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<Map<String, dynamic>> _tabs = [
    {'text': 'التشخيصات', 'icon': Icons.local_hospital},
    {'text': 'الأدوية', 'icon': Icons.medication},
    {'text': 'الحساسيات', 'icon': Icons.do_not_disturb_alt},
    {'text': 'التطعيمات', 'icon': Icons.vaccines},
    {'text': 'النتائج المخبرية', 'icon': Icons.science},
    {'text': 'نتائج التصوير', 'icon': Icons.image_search},
    {'text': 'العمليات', 'icon': Icons.medical_information},
    {'text': 'الزيارات', 'icon': Icons.calendar_month},
    {'text': 'الملفات', 'icon': Icons.folder_open},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    
    // Log activity: Viewing health record
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final profile = context.read<ProfileProvider>().currentProfile;
      context.read<AuditLogProvider>().logActivity(
        action: 'view',
        title: 'عرض السجل الصحي',
        details: 'تم عرض تفاصيل السجل الصحي لـ "${profile?.name ?? "المستخدم"}".',
      );
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profileProvider = context.watch<ProfileProvider>();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: MainAppBar(
        title: 'السجل الصحي',
        hasNotification: true,
        additionalActions: [
          _buildProfileSelector(context, profileProvider),
        ],
      ),
      drawer: Drawer(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: AppTheme.azureBlue),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.white.withOpacity(0.2),
                    backgroundImage: SafeImage.avatarImage(context.watch<AuthProvider>().currentUser?.photoUrl),
                    child: context.watch<AuthProvider>().currentUser?.photoUrl == null || SafeImage.avatarImage(context.watch<AuthProvider>().currentUser?.photoUrl) == null
                        ? const Icon(
                            Icons.health_and_safety,
                            size: 40,
                            color: Colors.white,
                          )
                        : null,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'لوحة التحكم',
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      color: Colors.white,
                      fontSize: 20,
                    ),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(
                Icons.manage_accounts,
                color: AppTheme.azureBlue,
              ),
              title: const Text('إدارة الملفات الصحية'),
              onTap: () {
                Navigator.pop(context);
                context.push('/profiles');
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.perm_identity_rounded,
                color: AppTheme.azureBlue,
              ),
              title: const Text('إعدادات الحساب'),
              onTap: () {
                Navigator.pop(context);
                context.push('/settings/account');
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.app_settings_alt,
                color: AppTheme.azureBlue,
              ),
              title: const Text('الاعدادات و الخصوصية'),
              onTap: () {
                Navigator.pop(context);
                context.push('/settings/menu');
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.support_agent,
                color: AppTheme.azureBlue,
              ),
              title: const Text('المساعدة والدعم'),
              onTap: () {
                Navigator.pop(context);
                context.push('/settings/help_support');
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.app_shortcut_rounded,
                color: AppTheme.azureBlue,
              ),
              title: const Text('حول التطبيق'),
              onTap: () {
                Navigator.pop(context);
                context.push('/settings/about');
              },
            ),
          ],
        ),
      ),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverToBoxAdapter(
              child: const Padding(
                padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: ProfileSummaryWidget(),
              ),
            ),
            SliverPersistentHeader(
              pinned: true,
              delegate: _SliverTabDelegate(
                child: _buildModernTabSwitcher(),
              ),
            ),
          ];
        },
        body: TabBarView(
          controller: _tabController,
          children: const [
            DiagnosesTabWidget(),
            MedicationsTabWidget(),
            AllergiesTabWidget(),
            VaccinationsTabWidget(),
            LabResultsTabWidget(),
            ImagingResultsTabWidget(),
            SurgeriesTabWidget(),
            VisitsTabWidget(),
            FileViewerTabWidget(),
          ],
        ),
      ),
      floatingActionButton: const EmergencyFloatingButton(),
    );
  }

  Widget _buildModernTabSwitcher() {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      height: 70,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: _tabs.length,
        itemBuilder: (context, index) {
          return AnimatedBuilder(
            animation: _tabController,
            builder: (context, child) {
              final isCurrent = _tabController.index == index;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _tabController.animateTo(index);
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: isCurrent ? AppTheme.azureBlue : Theme.of(context).cardTheme.color,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: isCurrent
                        ? [
                            BoxShadow(
                              color: AppTheme.azureBlue.withValues(alpha: 0.25),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            )
                          ]
                        : [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.02),
                              blurRadius: 2,
                              offset: const Offset(0, 1),
                            )
                          ],
                    border: Border.all(
                      color: isCurrent ? AppTheme.azureBlue : Colors.grey.withValues(alpha: 0.1),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _tabs[index]['icon'],
                        size: 18,
                        color: isCurrent ? Colors.white : Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _tabs[index]['text'],
                        style: TextStyle(
                          color: isCurrent ? Colors.white : Theme.of(context).colorScheme.onSurfaceVariant,
                          fontWeight: isCurrent ? FontWeight.bold : FontWeight.w500,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildProfileSelector(BuildContext context, ProfileProvider provider) {
    return PopupMenuButton<String>(
      icon: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: AppTheme.azureBlue.withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.people_outline, color: AppTheme.azureBlue, size: 22),
      ),
      onSelected: (id) => provider.switchProfile(id),
      itemBuilder: (context) {
        return provider.availableProfiles.map((p) {
          final isSelected = p.id == provider.currentProfile?.id;
          return PopupMenuItem(
            value: p.id,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 12,
                  backgroundColor: isSelected ? AppTheme.azureBlue : Colors.grey.shade200,
                  child: Icon(
                    p.isMain ? Icons.person : Icons.family_restroom,
                    size: 14,
                    color: isSelected ? Colors.white : Colors.grey,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  p.name,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected ? AppTheme.azureBlue : Colors.black87,
                  ),
                ),
              ],
            ),
          );
        }).toList();
      },
    );
  }
}

class _SliverTabDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;

  _SliverTabDelegate({required this.child});

  @override
  double get minExtent => 70;
  @override
  double get maxExtent => 70;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: child,
    );
  }

  @override
  bool shouldRebuild(_SliverTabDelegate oldDelegate) {
    return false;
  }
}
