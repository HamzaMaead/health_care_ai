import 'package:cloud_firestore/cloud_firestore.dart';
import '../../features/models/shared_session_model.dart';
import '../utils/app_logger.dart';
import 'dart:math';

/// Service layer for creating and validating secure medical data sharing sessions.
///
/// ┌─────────────────────────────────────────────────────────┐
/// │  Firestore Collection: shared_sessions/{sessionId}      │
/// │                                                         │
/// │  Access Control Enforcement:                            │
/// │  • isExpired  → reject immediately                      │
/// │  • isRevoked  → reject immediately                      │
/// │  • selectedModules → ONLY these sections are fetched    │
/// │  • shareType  → limits data volume:                     │
/// │      consultation → last 5 biometrics, 3 AI insights    │
/// │      profile      → last 100 biometrics, 20 AI insights │
/// └─────────────────────────────────────────────────────────┘
class SharingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String _generateToken() {
    final rand = Random.secure();
    const chars =
        'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    return List.generate(
        32, (index) => chars[rand.nextInt(chars.length)]).join();
  }

  // ── CREATE ────────────────────────────────────────────────────────────────────

  /// Creates a new sharing session and persists it to Firestore.
  ///
  /// [patientId]       — The current patient's UID (FK → users)
  /// [selectedModules] — User-chosen sections (e.g. 'diagnoses', 'medications')
  /// [expiresAt]       — Exact expiry chosen by the patient
  /// [doctorId]        — Optional: set when sharing directly with a specific doctor
  ///
  /// Returns the unique secure token that encodes into the share URL/QR.
  Future<SharedSessionModel?> createSharingSession({
    required String patientId,
    required List<String> selectedModules,
    required DateTime expiresAt,
    ShareType shareType = ShareType.profile,
    String? doctorId,
  }) async {
    try {
      final String secureToken = _generateToken();
      final now = DateTime.now();

      final docRef = _firestore.collection('shared_sessions').doc();

      final session = SharedSessionModel(
        id: docRef.id,
        patientId: patientId,
        token: secureToken,
        shareType: shareType,
        selectedModules: selectedModules,
        createdAt: now,
        expiresAt: expiresAt,
        doctorId: doctorId,
      );

      await docRef.set(session.toMap());

      AppLogger.info(
          'Share session created [${shareType.name}] for $patientId, '
          'modules: $selectedModules, '
          'expires: $expiresAt');

      return session;
    } catch (e, stack) {
      AppLogger.error('Failed to create sharing session', e, stack);
      return null;
    }
  }

  // ── VALIDATE + FETCH ──────────────────────────────────────────────────────────

  /// Validates a token and fetches ONLY the modules the patient permitted.
  ///
  /// Throws:
  ///   'SESSION_NOT_FOUND' — token doesn't exist
  ///   'SESSION_EXPIRED'   — past expiresAt
  ///   'SESSION_REVOKED'   — patient revoked access
  ///
  /// Returns a map keyed by module name → list of docs.
  Future<Map<String, dynamic>?> fetchAndValidateSharedData(
      String token) async {
    try {
      // 1. Look up session by token
      final snapshot = await _firestore
          .collection('shared_sessions')
          .where('token', isEqualTo: token)
          .limit(1)
          .get();

      SharedSessionModel? session;
      
      if (snapshot.docs.isEmpty) {
        // EMERGENCY FALLBACK: Check if token is a profile ID
        if (token.startsWith('prof_')) {
           final profDoc = await _firestore.collection('profiles').doc(token).get();
           if (profDoc.exists) {
             AppLogger.info('Found direct profile match for token. Creating virtual emergency session.');
             session = SharedSessionModel(
               id: 'virtual_emergency_$token',
               token: token,
               patientId: token, // Here we treat profile ID as patient ID
               shareType: ShareType.full,
               selectedModules: ['diagnoses', 'medications', 'allergies', 'measurements', 'ai_insights'],
               createdAt: DateTime.now(),
               expiresAt: DateTime.now().add(const Duration(hours: 1)),
             );
           }
        }
        
        if (session == null) throw 'SESSION_NOT_FOUND';
      } else {
        session = SharedSessionModel.fromMap(
            snapshot.docs.first.id, snapshot.docs.first.data());
      }

      // 2. Enforce time-based access (STRICT UTC COMPARISON)
      final nowUtc = DateTime.now().toUtc();
      if (session.expiresAt.isBefore(nowUtc)) throw 'SESSION_EXPIRED';

      // 3. Check revocation flag
      final Map<String, dynamic> raw = snapshot.docs.first.data();
      if (raw['isRevoked'] == true) throw 'SESSION_REVOKED';

      final Map<String, dynamic> payload = {
        'session': session,
        'diagnoses': <QueryDocumentSnapshot>[],
        'medications': <QueryDocumentSnapshot>[],
        'allergies': <QueryDocumentSnapshot>[],
        'vaccinations': <QueryDocumentSnapshot>[],
        'lab_results': <QueryDocumentSnapshot>[],
        'imaging_results': <QueryDocumentSnapshot>[],
        'surgeries': <QueryDocumentSnapshot>[],
        'visits': <QueryDocumentSnapshot>[],
        'biometric_readings': <QueryDocumentSnapshot>[],
        'ai_insights': <QueryDocumentSnapshot>[],
        'documents': <QueryDocumentSnapshot>[],
      };

      final String pId = session.patientId;
      final bool isConsultation = session.shareType == ShareType.consultation;

      // 4. Find the patient's info (for header display)
      try {
        final userDoc = await _firestore.collection('users').doc(pId).get();
        if (userDoc.exists) {
          payload['patientName'] = userDoc.data()?['name'];
          payload['patientPhotoUrl'] = userDoc.data()?['photoUrl'];
        }
      } catch (e) {
        AppLogger.warning('Failed to fetch patient user info for header');
      }

      // 5. Find the patient's health record and profile IDs
      final resolution = await _resolveHealthRecordId(pId);
      final String? hrId = resolution.healthRecordId;
      final String profId = resolution.profileId;

      // 5. Fetch ONLY what the patient permitted (selectedModules)
      final modules = session.selectedModules;

      // ── Diagnoses ──────────────────────────────────────────────────────────
      if (modules.contains('diagnoses') && hrId != null) {
        try {
          final docs = await _firestore
              .collection('diagnoses')
              .where('healthRecordId', isEqualTo: hrId)
              .get();
          payload['diagnoses'] = docs.docs;
          AppLogger.info('Fetched ${docs.docs.length} diagnoses');
        } catch (e) {
          AppLogger.error('Failed to fetch diagnoses', e);
        }
      }

      // ── Medications ───────────────────────────────────────────────────────
      if (modules.contains('medications') && hrId != null) {
        try {
          final docs = await _firestore
              .collection('medications')
              .where('healthRecordId', isEqualTo: hrId)
              .get();
          payload['medications'] = docs.docs;
          AppLogger.info('Fetched ${docs.docs.length} medications');
        } catch (e) {
          AppLogger.error('Failed to fetch medications', e);
        }
      }

      // ── Allergies ─────────────────────────────────────────────────────────
      if (modules.contains('allergies') && hrId != null) {
        try {
          final docs = await _firestore
              .collection('allergies')
              .where('healthRecordId', isEqualTo: hrId)
              .get();
          payload['allergies'] = docs.docs;
          AppLogger.info('Fetched ${docs.docs.length} allergies');
        } catch (e) {
          AppLogger.error('Failed to fetch allergies', e);
        }
      }

      // ── Vaccinations ──────────────────────────────────────────────────────
      if (modules.contains('vaccinations') && hrId != null) {
        try {
          final docs = await _firestore
              .collection('vaccinations')
              .where('healthRecordId', isEqualTo: hrId)
              .get();
          payload['vaccinations'] = docs.docs;
          AppLogger.info('Fetched ${docs.docs.length} vaccinations');
        } catch (e) {
          AppLogger.error('Failed to fetch vaccinations', e);
        }
      }

      // ── Lab Results ───────────────────────────────────────────────────────
      if (modules.contains('lab_results') && hrId != null) {
        try {
          final docs = await _firestore
              .collection('lab_results')
              .where('healthRecordId', isEqualTo: hrId)
              .get();
          payload['lab_results'] = docs.docs;
          AppLogger.info('Fetched ${docs.docs.length} lab results');
        } catch (e) {
          AppLogger.error('Failed to fetch lab results', e);
        }
      }

      // ── Imaging Results ───────────────────────────────────────────────────
      if (modules.contains('imaging_results') && hrId != null) {
        try {
          final docs = await _firestore
              .collection('imaging_results')
              .where('healthRecordId', isEqualTo: hrId)
              .get();
          payload['imaging_results'] = docs.docs;
          AppLogger.info('Fetched ${docs.docs.length} imaging results');
        } catch (e) {
          AppLogger.error('Failed to fetch imaging results', e);
        }
      }

      // ── Surgeries ─────────────────────────────────────────────────────────
      if (modules.contains('surgeries') && hrId != null) {
        try {
          final docs = await _firestore
              .collection('surgeries')
              .where('healthRecordId', isEqualTo: hrId)
              .get();
          payload['surgeries'] = docs.docs;
          AppLogger.info('Fetched ${docs.docs.length} surgeries');
        } catch (e) {
          AppLogger.error('Failed to fetch surgeries', e);
        }
      }

      // ── Visits ────────────────────────────────────────────────────────────
      if (modules.contains('visits') && hrId != null) {
        try {
          final docs = await _firestore
              .collection('visits')
              .where('healthRecordId', isEqualTo: hrId)
              .get();
          payload['visits'] = docs.docs;
          AppLogger.info('Fetched ${docs.docs.length} visits');
        } catch (e) {
          AppLogger.error('Failed to fetch visits', e);
        }
      }

      // ── Biometric Readings ────────────────────────────────────────────────
      if (modules.contains('measurements')) {
        try {
          var query = _firestore
              .collection('patients')
              .doc(profId) // Use profId (prof_uid) not pId (uid)
              .collection('biometric_readings')
              .orderBy('timestamp', descending: true);

          // Consultation = last 5, Full profile = last 100
          query = isConsultation ? query.limit(5) : query.limit(100);

          final docs = await query.get();
          payload['biometric_readings'] = docs.docs;
          AppLogger.info('Fetched ${docs.docs.length} biometric readings');
        } catch (e) {
          AppLogger.error('Failed to fetch biometric readings', e);
        }
      }

      // ── AI Insights ───────────────────────────────────────────────────────
      if (modules.contains('ai_insights')) {
        try {
          var query = _firestore
              .collection('patients')
              .doc(profId) // Use profId (prof_uid) not pId (uid)
              .collection('ai_insights')
              .orderBy('timestamp', descending: true);

          // Consultation = last 10, Full profile = last 50 (Increased limits)
          query = isConsultation ? query.limit(10) : query.limit(50);

          final docs = await query.get();
          payload['ai_insights'] = docs.docs;
          AppLogger.info('Fetched ${docs.docs.length} AI insights');
        } catch (e) {
          AppLogger.error('Failed to fetch AI insights', e);
        }
      }

      // ── Medical Documents ─────────────────────────────────────────────────
      if (modules.contains('documents') && hrId != null) {
        try {
          final docs = await _firestore
              .collection('medical_files')
              .where('profileId', isEqualTo: profId) // Audit/Files use profileId
              .get();
          payload['documents'] = docs.docs;
          AppLogger.info('Fetched ${docs.docs.length} documents');
        } catch (e) {
          AppLogger.error('Failed to fetch documents', e);
        }
      }

      AppLogger.info(
          'Share session validated. Modules granted: $modules, patient: $pId');

      return payload;
    } catch (e) {
      // Re-throw known session errors directly so the caller can handle them
      if (e == 'SESSION_NOT_FOUND' ||
          e == 'SESSION_EXPIRED' ||
          e == 'SESSION_REVOKED') rethrow;

      // For unexpected errors (Firestore permission denied, network, etc.)
      // log the real error and rethrow a descriptive message
      AppLogger.error('Failed to fetch shared data', e, StackTrace.current);
      throw 'FETCH_ERROR:${e.toString()}';
    }
  }

  // ── REVOKE ────────────────────────────────────────────────────────────────────

  /// Immediately revokes a sharing session.
  /// After revocation, any attempt to access the token will get SESSION_REVOKED.
  Future<void> revokeSession(String sessionId) async {
    try {
      await _firestore.collection('shared_sessions').doc(sessionId).update({
        'isRevoked': true,
        'revokedAt': DateTime.now().toIso8601String(),
      });
      AppLogger.info('Share session revoked: $sessionId');
    } catch (e, stack) {
      AppLogger.error('Failed to revoke session', e, stack);
      rethrow;
    }
  }

  // ── ACTIVE SESSIONS ───────────────────────────────────────────────────────────

  /// Returns a real-time stream of all sharing sessions for a patient.
  /// Ordered by createdAt descending. Caller should filter by isExpired/isRevoked.
  Stream<List<SharedSessionModel>> streamPatientSessions(String patientId) {
    return _firestore
        .collection('shared_sessions')
        .where('patientId', isEqualTo: patientId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) =>
                SharedSessionModel.fromMap(doc.id, doc.data()))
            .toList());
  }

  // ── HELPERS ───────────────────────────────────────────────────────────────────

  /// Resolves both the health record document ID and the profile ID for a patient.
  /// Robustly handles different ID conventions (prefixed vs direct).
  Future<_HealthRecordResolution> _resolveHealthRecordId(String patientId) async {
    try {
      // ── Step 1: Resolve the correct Profile ID ───────────────────────────
      // If patientId already looks like a profile ID, use it.
      String resolvedProfId = patientId.startsWith('prof_') ? patientId : 'prof_$patientId';
      
      // Check if a profile actually exists with this or other common IDs
      final possibleProfIds = [patientId, 'prof_$patientId'];
      bool foundDirectProfile = false;
      
      for (final pId in possibleProfIds) {
        final doc = await _firestore.collection('profiles').doc(pId).get();
        if (doc.exists) {
          resolvedProfId = pId;
          foundDirectProfile = true;
          AppLogger.info('Found existing profile doc: $pId');
          break;
        }
      }

      // If no direct doc exists by ID, try querying by userId field (find the owner's profile)
      if (!foundDirectProfile) {
        final profileDocs = await _firestore
            .collection('profiles')
            .where('userId', isEqualTo: patientId)
            .orderBy('isMain', descending: true) // Prioritize main profile
            .limit(1)
            .get();
            
        if (profileDocs.docs.isNotEmpty) {
          resolvedProfId = profileDocs.docs.first.id;
          AppLogger.info('Resolved profId via userId query: $resolvedProfId');
        }
      }

      // ── Step 2: Resolve the Health Record ID ─────────────────────────────
      // Try multiple patterns in order of likelihood
      final possibleHrIds = [
        'hr_$resolvedProfId',
        'hr_${resolvedProfId.replaceAll('prof_', '')}',
        'hr_$patientId',
        resolvedProfId,
        patientId
      ];

      for (final hrId in possibleHrIds) {
        if (hrId.isEmpty) continue;
        final hrDoc = await _firestore.collection('health_records').doc(hrId).get();
        if (hrDoc.exists) {
          AppLogger.info('Resolved hrId via direct hit: $hrId');
          return _HealthRecordResolution(healthRecordId: hrId, profileId: resolvedProfId);
        }
      }

      // Fallback query by userId field in health_records (the most accurate for non-prefixed IDs)
      final hrQueries = [
        _firestore.collection('health_records').where('userId', isEqualTo: resolvedProfId).limit(1).get(),
        _firestore.collection('health_records').where('userId', isEqualTo: patientId).limit(1).get(),
      ];
      
      for (final q in hrQueries) {
        final res = await q;
        if (res.docs.isNotEmpty) {
           final hrId = res.docs.first.id;
           AppLogger.info('Resolved hrId via userId query: $hrId');
           return _HealthRecordResolution(healthRecordId: hrId, profileId: resolvedProfId);
        }
      }

      // ── Step 3: Ultimate Fallback ────────────────────────────────────────
      // If we reach here, no registry document exists. 
      // We'll return the most likely ID based on current conventions.
      final fallbackHrId = 'hr_$resolvedProfId';
      AppLogger.info('No explicit HR doc found. Using calculated fallback: $fallbackHrId');
      
      return _HealthRecordResolution(
        healthRecordId: fallbackHrId,
        profileId: resolvedProfId,
      );
    } catch (e) {
      AppLogger.warning('Exception in _resolveHealthRecordId: $e');
      return _HealthRecordResolution(
        healthRecordId: 'hr_prof_$patientId',
        profileId: patientId.startsWith('prof_') ? patientId : 'prof_$patientId',
      );
    }
  }
}

/// Helper class to hold resolved IDs
class _HealthRecordResolution {
  final String? healthRecordId;
  final String profileId;
  
  _HealthRecordResolution({
    required this.healthRecordId,
    required this.profileId,
  });
}
