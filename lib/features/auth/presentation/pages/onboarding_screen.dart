import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';


class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPageIndex = 0;

  final List<Map<String, dynamic>> _pages = [
    {
      'title': 'مرحباً بك في HealthyCareAI',
      'description': 'السجل الصحي الموحد لإدارة الأمراض المزمنة بنظام ذكي متكامل يوفر لك ولطبيبك العناية المثلى.',
      'icon': Icons.monitor_heart,
    },
    {
      'title': 'ميزات التطبيق الرئيسية',
      'description': 'تتبع حيوياتك، احصل على تذكيرات بأدويتك، وتواصل مع أطبائك بكل سهولة ويسر من مكان واحد.',
      'icon': Icons.tune,
    },
    {
      'title': 'الأمان والخصوصية',
      'description': 'بياناتك الصحية مشفرة ومحفوظة بأعلى درجات الأمان والخصوصية. أمان معلوماتك من أولوياتنا.',
      'icon': Icons.security,
    },
    {
      'title': 'البدء الآن',
      'description': 'قم بتسجيل الدخول أو إنشاء حساب جديد للبدء في رحلة إدارة صحتك بذكاء.',
      'icon': Icons.rocket_launch,
    },
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onNext() {
    if (_currentPageIndex < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      context.go('/login');
    }
  }

  void _onSkip() {
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Skip button
            Align(
              alignment: Alignment.topRight,
              child: TextButton(
                onPressed: _onSkip,
                child: const Text('تخطي', style: TextStyle(color: AppTheme.subtitleColor)),
              ),
            ),
            
            // Page View
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _pages.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentPageIndex = index;
                  });
                },
                itemBuilder: (context, index) {
                  return SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _pages[index]['icon'] as IconData,
                            size: 120,
                            color: AppTheme.azureBlue,
                          ),
                          const SizedBox(height: 40),
                          Text(
                            _pages[index]['title'] as String,
                            style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 28),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _pages[index]['description'] as String,
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              height: 1.5,
                              color: AppTheme.subtitleColor,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            
            // Bottom controls
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Indicators
                  Row(
                    children: List.generate(
                      _pages.length,
                      (index) => Container(
                        margin: const EdgeInsets.only(left: 8),
                        height: 8,
                        width: _currentPageIndex == index ? 24 : 8,
                        decoration: BoxDecoration(
                          color: _currentPageIndex == index
                              ? AppTheme.azureBlue
                              : AppTheme.azureBlue.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                  
                  // Next / Start Button
                  ElevatedButton(
                    onPressed: _onNext,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    child: Text(
                      _currentPageIndex == _pages.length - 1 ? 'ابدأ الآن' : 'التالي',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
