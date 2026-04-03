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
  Future<SharedSessionModel?> createShareSession({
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

      if (snapshot.docs.isEmpty) throw 'SESSION_NOT_FOUND';

      final session = SharedSessionModel.fromMap(
          snapshot.docs.first.id, snapshot.docs.first.data());

      // 2. Enforce time-based access
      if (session.isExpired) throw 'SESSION_EXPIRED';

      // 3. Check revocation flag
      final raw = snapshot.docs.first.data();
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

      // 4. Find the patient's health record ID
      String? hrId = await _resolveHealthRecordId(pId);

      // 5. Fetch ONLY what the patient permitted (selectedModules)
      final modules = session.selectedModules;

      // ── Diagnoses ──────────────────────────────────────────────────────────
      if (modules.contains('diagnoses') && hrId != null) {
        final docs = await _firestore
            .collection('diagnoses')
            .where('healthRecordId', isEqualTo: hrId)
            .get();
        payload['diagnoses'] = docs.docs;
        AppLogger.info('Fetched ${docs.docs.length} diagnoses');
      }

      // ── Medications ───────────────────────────────────────────────────────
      if (modules.contains('medications') && hrId != null) {
        final docs = await _firestore
            .collection('medications')
            .where('healthRecordId', isEqualTo: hrId)
            .get();
        payload['medications'] = docs.docs;
        AppLogger.info('Fetched ${docs.docs.length} medications');
      }

      // ── Allergies ─────────────────────────────────────────────────────────
      if (modules.contains('allergies') && hrId != null) {
        final docs = await _firestore
            .collection('allergies')
            .where('healthRecordId', isEqualTo: hrId)
            .get();
        payload['allergies'] = docs.docs;
        AppLogger.info('Fetched ${docs.docs.length} allergies');
      }

      // ── Vaccinations ──────────────────────────────────────────────────────
      if (modules.contains('vaccinations') && hrId != null) {
        final docs = await _firestore
            .collection('vaccinations')
            .where('healthRecordId', isEqualTo: hrId)
            .get();
        payload['vaccinations'] = docs.docs;
        AppLogger.info('Fetched ${docs.docs.length} vaccinations');
      }

      // ── Lab Results ───────────────────────────────────────────────────────
      if (modules.contains('lab_results') && hrId != null) {
        final docs = await _firestore
            .collection('lab_results')
            .where('healthRecordId', isEqualTo: hrId)
            .get();
        payload['lab_results'] = docs.docs;
        AppLogger.info('Fetched ${docs.docs.length} lab results');
      }

      // ── Imaging Results ───────────────────────────────────────────────────
      if (modules.contains('imaging_results') && hrId != null) {
        final docs = await _firestore
            .collection('imaging_results')
            .where('healthRecordId', isEqualTo: hrId)
            .get();
        payload['imaging_results'] = docs.docs;
        AppLogger.info('Fetched ${docs.docs.length} imaging results');
      }

      // ── Surgeries ─────────────────────────────────────────────────────────
      if (modules.contains('surgeries') && hrId != null) {
        final docs = await _firestore
            .collection('surgeries')
            .where('healthRecordId', isEqualTo: hrId)
            .get();
        payload['surgeries'] = docs.docs;
        AppLogger.info('Fetched ${docs.docs.length} surgeries');
      }

      // ── Visits ────────────────────────────────────────────────────────────
      if (modules.contains('visits') && hrId != null) {
        final docs = await _firestore
            .collection('visits')
            .where('healthRecordId', isEqualTo: hrId)
            .get();
        payload['visits'] = docs.docs;
        AppLogger.info('Fetched ${docs.docs.length} visits');
      }

      // ── Biometric Readings ────────────────────────────────────────────────
      if (modules.contains('measurements')) {
        var query = _firestore
            .collection('patients')
            .doc(pId)
            .collection('biometric_readings')
            .orderBy('timestamp', descending: true);

        // Consultation = last 5, Full profile = last 100
        query = isConsultation ? query.limit(5) : query.limit(100);

        final docs = await query.get();
        payload['biometric_readings'] = docs.docs;
        AppLogger.info('Fetched ${docs.docs.length} biometric readings');
      }

      // ── AI Insights ───────────────────────────────────────────────────────
      if (modules.contains('ai_insights')) {
        var query = _firestore
            .collection('patients')
            .doc(pId)
            .collection('ai_insights')
            .orderBy('timestamp', descending: true);

        // Consultation = last 10, Full profile = last 50 (Increased limits)
        query = isConsultation ? query.limit(10) : query.limit(50);

        final docs = await query.get();
        payload['ai_insights'] = docs.docs;
        AppLogger.info('Fetched ${docs.docs.length} AI insights');
      }

      // ── Medical Documents ─────────────────────────────────────────────────
      if (modules.contains('documents') && hrId != null) {
        final docs = await _firestore
            .collection('medical_files')
            .where('healthRecordId', isEqualTo: hrId)
            .get();
        payload['documents'] = docs.docs;
        AppLogger.info('Fetched ${docs.docs.length} documents');
      }

      AppLogger.info(
          'Share session validated. Modules granted: $modules, patient: $pId');

      return payload;
    } catch (e) {
      if (e == 'SESSION_NOT_FOUND' ||
          e == 'SESSION_EXPIRED' ||
          e == 'SESSION_REVOKED') rethrow;
      AppLogger.error(
          'Failed to fetch shared data', e, StackTrace.current);
      return null;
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

  Future<String?> _resolveHealthRecordId(String patientId) async {
    try {
      final hrDocs = await _firestore
          .collection('health_records')
          .where('userId', isEqualTo: patientId)
          .limit(1)
          .get();

      if (hrDocs.docs.isNotEmpty) {
        return hrDocs.docs.first.id;
      }
      // Fallback to conventional ID
      return 'hr_$patientId';
    } catch (e) {
      AppLogger.warning('Could not resolve healthRecordId for $patientId');
      return 'hr_$patientId';
    }
  }
}
