import 'package:flutter/material.dart';
import '../../features/models/audit_log_model.dart';
import '../../features/models/audit_log_repository.dart';
import 'auth_provider.dart';
import 'profile_provider.dart';

class AuditLogProvider extends ChangeNotifier {
  final AuditLogRepository _repository = AuditLogRepository();
  final AuthProvider _authProvider;
  final ProfileProvider _profileProvider;

  List<AuditLogModel> _logs = [];
  bool _isLoading = false;

  List<AuditLogModel> get logs => _logs;
  bool get isLoading => _isLoading;

  AuditLogProvider(this._authProvider, this._profileProvider);

  Future<void> fetchLogs() async {
    _isLoading = true;
    notifyListeners();

    try {
      if (_authProvider.currentUserRole == 'doctor') {
        _logs = await _repository.getLogsForUser(_authProvider.currentUser?.id ?? '');
      } else {
        final profileId = _profileProvider.currentProfile?.id;
        if (profileId != null) {
          _logs = await _repository.getLogsForProfile(profileId);
        } else {
          _logs = await _repository.getLogsForUser(_authProvider.currentUser?.id ?? '');
        }
      }
    } catch (e) {
      debugPrint('Error fetching audit logs: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logActivity({
    required String action,
    required String title,
    required String details,
    String? profileId,
  }) async {
    final userId = _authProvider.currentUser?.id;
    if (userId == null) return;

    final log = AuditLogModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: userId,
      profileId: profileId ?? _profileProvider.currentProfile?.id ?? '',
      action: action,
      title: title,
      details: details,
      time: DateTime.now(),
    );

    await _repository.create(log);
    // Refresh logs if needed
    await fetchLogs();
  }
}
