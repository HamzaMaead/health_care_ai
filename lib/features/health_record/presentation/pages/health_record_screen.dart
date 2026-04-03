import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/main_app_bar.dart';
import '../../../../core/widgets/bottom_nav_bar.dart';
import '../../../../core/widgets/emergency_floating_button.dart';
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

class HealthRecordScreen extends StatelessWidget {
  const HealthRecordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 9, // Increased from 6 to 9
      child: Scaffold(
        appBar: MainAppBar(
          title: 'السجل الصحي',
          hasNotification: true,
          additionalActions: const [],
        ),
        drawer: const Drawer(),
        body: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: ProfileSummaryWidget(),
            ),
            Container(
              decoration: BoxDecoration(
                color: AppTheme.pureWhite,
                border: Border(
                  bottom: BorderSide(
                    color: Colors.grey.withValues(alpha: 0.2),
                    width: 1,
                  ),
                ),
              ),
              child: const TabBar(
                isScrollable: true,
                labelColor: AppTheme.azureBlue,
                unselectedLabelColor: AppTheme.subtitleColor,
                indicatorColor: AppTheme.azureBlue,
                indicatorWeight: 3,
                tabAlignment: TabAlignment.center,
                tabs: [
                  Tab(text: 'التشخيصات'),
                  Tab(text: 'الأدوية'),
                  Tab(text: 'الحساسيات'),
                  Tab(text: 'التطعيمات'),
                  Tab(text: 'النتائج المخبرية'),
                  Tab(text: 'نتائج التصوير'),
                  Tab(text: 'العمليات والإجراءات'),
                  Tab(text: 'الزيارات الطبية'),
                  Tab(text: 'عارض الملفات'),
                ],
              ),
            ),
            const Expanded(
              child: TabBarView(
                children: [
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
          ],
        ),
        floatingActionButton: const EmergencyFloatingButton(),
        extendBody: true,
        bottomNavigationBar: const BottomNavBar(currentIndex: 1),
      ),
    );
  }
}
