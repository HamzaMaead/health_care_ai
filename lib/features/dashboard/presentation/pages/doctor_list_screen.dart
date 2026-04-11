import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/main_app_bar.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../../core/utils/safe_image_provider.dart';
import '../../../models/user_model.dart';
import '../../../models/user_repository.dart';
import '../../../models/chat_session_model.dart';
import '../../../models/chat_session_repository.dart';

/// Displays all doctors from the `users` collection (role == 'doctor').
/// Per Ironclad Rule 1 — no DoctorProfile table is accessed here.
/// All doctor info (name, specialization, workplace) comes from [UserModel].
///
/// When a patient taps a doctor, this screen calls [getOrCreateSession]
/// and navigates to the ChatScreen.
class DoctorListScreen extends StatefulWidget {
  const DoctorListScreen({super.key});

  @override
  State<DoctorListScreen> createState() => _DoctorListScreenState();
}

class _DoctorListScreenState extends State<DoctorListScreen> {
  final UserRepository _userRepository = UserRepository();
  final ChatSessionRepository _chatRepo = ChatSessionRepository();

  List<UserModel> _doctors = [];
  List<UserModel> _filtered = [];
  bool _isLoading = true;
  String _searchQuery = '';
  String? _selectedSpecialization;

  @override
  void initState() {
    super.initState();
    _loadDoctors();
  }

  Future<void> _loadDoctors() async {
    setState(() => _isLoading = true);
    try {
      final doctors = await _userRepository.getDoctors();
      if (mounted) {
        setState(() {
          _doctors = doctors;
          _filtered = doctors;
          _isLoading = false;
        });
      }
    } catch (e, stack) {
      AppLogger.error('Failed to load doctors', e, stack);
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _filterDoctors(String query) {
    setState(() {
      _searchQuery = query;
      _applyFilters();
    });
  }

  void _filterBySpec(String? spec) {
    setState(() {
      _selectedSpecialization = spec;
      _applyFilters();
    });
  }

  void _applyFilters() {
    _filtered = _doctors.where((d) {
      final matchesSearch = _searchQuery.isEmpty ||
          d.name.contains(_searchQuery) ||
          (d.specialization?.contains(_searchQuery) ?? false);
      final matchesSpec = _selectedSpecialization == null ||
          d.specialization == _selectedSpecialization;
      return matchesSearch && matchesSpec;
    }).toList();
  }

  List<String> get _specializations {
    final specs = _doctors
        .map((d) => d.specialization)
        .where((s) => s != null && s.isNotEmpty)
        .map((s) => s!)
        .toSet()
        .toList()
      ..sort();
    return specs;
  }

  Future<void> _startChat(UserModel doctor) async {
    final patient = context.read<AuthProvider>().currentUser;
    if (patient == null) return;

    try {
      final loadingSnack = ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(children: [
            SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.white)),
            SizedBox(width: 12),
            Text('جاري فتح المحادثة...'),
          ]),
          duration: Duration(seconds: 10),
        ),
      );

      final ChatSessionModel session = await _chatRepo.getOrCreateSession(
        patientId: patient.id,
        doctorId: doctor.id,
      );

      if (mounted) {
        loadingSnack.close();
        context.push(
          '/chat',
          extra: {
            'session': session,
            'otherUser': doctor,
          },
        );
      }
    } catch (e, stack) {
      AppLogger.error('Failed to start chat session', e, stack);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('❌ فشل فتح المحادثة')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MainAppBar(title: 'الأطباء المتاحون'),
      body: Column(
        children: [
          // ── Search Bar ────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: TextField(
              onChanged: _filterDoctors,
              decoration: InputDecoration(
                hintText: 'ابحث عن طبيب...',
                prefixIcon: const Icon(Icons.search, color: AppTheme.azureBlue),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none),
                filled: true,
                fillColor: Colors.grey.shade100,
              ),
            ),
          ),

          // ── Specialization Filter Chips ────────────────────────────────────
          if (_specializations.isNotEmpty)
            SizedBox(
              height: 48,
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                scrollDirection: Axis.horizontal,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: FilterChip(
                      label: const Text('الكل'),
                      selected: _selectedSpecialization == null,
                      onSelected: (_) => _filterBySpec(null),
                      selectedColor: AppTheme.azureBlue.withValues(alpha: 0.2),
                    ),
                  ),
                  ..._specializations.map(
                    (spec) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: FilterChip(
                        label: Text(spec),
                        selected: _selectedSpecialization == spec,
                        onSelected: (_) => _filterBySpec(spec),
                        selectedColor: AppTheme.azureBlue.withValues(alpha: 0.2),
                      ),
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 8),

          // ── Doctor List ───────────────────────────────────────────────────
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filtered.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.person_search,
                                size: 64,
                                color: Colors.grey.shade300),
                            const SizedBox(height: 16),
                            Text(
                              _searchQuery.isNotEmpty
                                  ? 'لا نتائج لـ "$_searchQuery"'
                                  : 'لا يوجد أطباء مسجلون حالياً',
                              style: const TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadDoctors,
                        child: ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: _filtered.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final doctor = _filtered[index];
                            return _DoctorCard(
                              doctor: doctor,
                              onTap: () => _startChat(doctor),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

class _DoctorCard extends StatelessWidget {
  final UserModel doctor;
  final VoidCallback onTap;

  const _DoctorCard({required this.doctor, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Avatar
              CircleAvatar(
                radius: 28,
                backgroundColor: AppTheme.emeraldGreen.withValues(alpha: 0.12),
                backgroundImage: SafeImage.avatarImage(doctor.photoUrl),
                child: doctor.photoUrl == null || SafeImage.avatarImage(doctor.photoUrl) == null
                    ? const Icon(Icons.medical_services,
                        color: AppTheme.emeraldGreen, size: 30)
                    : null,
              ),
              const SizedBox(width: 12),
              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      doctor.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      doctor.specialization ?? 'ممارس عام',
                      style: TextStyle(
                          color: AppTheme.emeraldGreen.withValues(alpha: 0.9),
                          fontSize: 13),
                    ),
                    if (doctor.workplace != null &&
                        doctor.workplace!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        doctor.workplace!,
                        style: const TextStyle(
                            color: Colors.grey, fontSize: 12),
                      ),
                    ],
                  ],
                ),
              ),
              // CTA
              ElevatedButton.icon(
                onPressed: onTap,
                icon: const Icon(Icons.chat_bubble_outline, size: 16),
                label: const Text('استشارة'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.emeraldGreen,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  textStyle: const TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
