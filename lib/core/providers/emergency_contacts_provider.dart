import 'package:flutter/material.dart';
import '../../features/models/emergency_contact_model.dart';
import '../../features/models/emergency_contact_repository.dart';
import 'profile_provider.dart';
import '../utils/app_logger.dart';

class EmergencyContactsProvider extends ChangeNotifier {
  final ProfileProvider profileProvider;
  final EmergencyContactRepository _repository = EmergencyContactRepository();

  bool _isLoading = false;
  String? _lastFetchedProfileId;
  List<EmergencyContactModel> _contacts = [];

  EmergencyContactsProvider(this.profileProvider) {
    _checkAndFetchRecords();
  }

  bool get isLoading => _isLoading;
  List<EmergencyContactModel> get contacts => List.unmodifiable(_contacts);

  void update(ProfileProvider newProfile) {
    if (newProfile.currentProfile?.id != _lastFetchedProfileId) {
      _checkAndFetchRecords();
    }
  }

  Future<void> _checkAndFetchRecords() async {
    final currentProfileId = profileProvider.currentProfile?.id;
    
    if (currentProfileId == null) {
      _contacts = [];
      _lastFetchedProfileId = null;
      notifyListeners();
      return;
    }

    _lastFetchedProfileId = currentProfileId;
    _isLoading = true;
    notifyListeners();

    try {
      _contacts = await _repository.getUserRecords(currentProfileId);
      AppLogger.info('Fetched ${_contacts.length} emergency contacts for profile $currentProfileId');
    } catch (e, stack) {
      AppLogger.error('Failed to fetch emergency contacts', e, stack);  
      _contacts = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addContact(EmergencyContactModel contact) async {
    try {
      await _repository.create(contact);
      _contacts.add(contact);
      notifyListeners();
    } catch (e, stack) {
      AppLogger.error('Failed to add emergency contact', e, stack);  
    }
  }

  Future<void> updateContact(EmergencyContactModel contact) async {
    try {
      await _repository.update(contact);
      final index = _contacts.indexWhere((c) => c.id == contact.id);
      if (index != -1) {
        _contacts[index] = contact;
        notifyListeners();
      }
    } catch (e, stack) {
      AppLogger.error('Failed to update emergency contact', e, stack);  
    }
  }

  Future<void> deleteContact(String id) async {
    try {
      await _repository.delete(id);
      _contacts.removeWhere((c) => c.id == id);
      notifyListeners();
    } catch (e, stack) {
      AppLogger.error('Failed to delete emergency contact', e, stack);  
    }
  }
}
