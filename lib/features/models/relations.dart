import 'user_model.dart';
import 'profile_model.dart';
import 'health_record_model.dart';
import 'reminder_model.dart';
import 'emergency_contact_model.dart';
import 'medication_model.dart';
import 'vaccination_model.dart';
import 'visit_model.dart';
import 'lab_result_model.dart';
import 'imaging_result_model.dart';
import 'diagnosis_model.dart';
import 'alert_model.dart';
import 'chat_session_model.dart';
import 'message_model.dart';

// هذا الملف يوضح العلاقات المنطقية بين الموديلات
// مثال: كل User له Profile وله HealthRecord وله Reminders وله EmergencyContacts
// HealthRecord يربط كل البيانات الطبية للمريض
// ChatSession يربط المريض بالطبيب للاستشارات

class AppRelations {
  // ── User → Profile ────────────────────────────────────────────────────────────

  /// Returns the main family profile for this user, or null if none exists.
  /// Note: ProfileModel represents family sub-profiles (patients only).
  static ProfileModel? getUserMainProfile(
    UserModel user,
    List<ProfileModel> profiles,
  ) {
    try {
      return profiles.firstWhere(
        (p) => p.userId == user.id && p.isMain,
      );
    } catch (_) {
      return null;
    }
  }

  /// Returns ALL sub-profiles (family members) linked to this user.
  static List<ProfileModel> getUserProfiles(
    UserModel user,
    List<ProfileModel> profiles,
  ) {
    return profiles.where((p) => p.userId == user.id).toList();
  }

  // ── User → Health Records ─────────────────────────────────────────────────────

  static List<HealthRecordModel> getUserHealthRecords(
    UserModel user,
    List<HealthRecordModel> records,
  ) {
    return records.where((r) => r.userId == user.id).toList();
  }

  // ── User → Reminders ─────────────────────────────────────────────────────────

  static List<ReminderModel> getUserReminders(
    UserModel user,
    List<ReminderModel> reminders,
  ) {
    return reminders.where((r) => r.userId == user.id).toList();
  }

  // ── User → Emergency Contacts ─────────────────────────────────────────────────

  static List<EmergencyContactModel> getUserEmergencyContacts(
    UserModel user,
    List<EmergencyContactModel> contacts,
  ) {
    return contacts.where((c) => c.userId == user.id).toList();
  }

  // ── HealthRecord → Medical Data ───────────────────────────────────────────────

  static List<MedicationModel> getRecordMedications(
    HealthRecordModel record,
    List<MedicationModel> meds,
  ) {
    return meds.where((m) => m.healthRecordId == record.id).toList();
  }

  static List<VaccinationModel> getRecordVaccinations(
    HealthRecordModel record,
    List<VaccinationModel> vaccs,
  ) {
    return vaccs.where((v) => v.healthRecordId == record.id).toList();
  }

  static List<VisitModel> getRecordVisits(
    HealthRecordModel record,
    List<VisitModel> visits,
  ) {
    return visits.where((v) => v.healthRecordId == record.id).toList();
  }

  static List<LabResultModel> getRecordLabResults(
    HealthRecordModel record,
    List<LabResultModel> labs,
  ) {
    return labs.where((l) => l.healthRecordId == record.id).toList();
  }

  static List<ImagingResultModel> getRecordImagingResults(
    HealthRecordModel record,
    List<ImagingResultModel> imgs,
  ) {
    return imgs.where((i) => i.healthRecordId == record.id).toList();
  }

  static List<DiagnosisModel> getRecordDiagnoses(
    HealthRecordModel record,
    List<DiagnosisModel> diags,
  ) {
    return diags.where((d) => d.healthRecordId == record.id).toList();
  }

  static List<AlertModel> getRecordAlerts(
    HealthRecordModel record,
    List<AlertModel> alerts,
  ) {
    return alerts.where((a) => a.healthRecordId == record.id).toList();
  }

  // ── Chat: User → Sessions ─────────────────────────────────────────────────────

  /// Returns all sessions where [user] is the patient.
  static List<ChatSessionModel> getPatientSessions(
    UserModel user,
    List<ChatSessionModel> sessions,
  ) {
    return sessions.where((s) => s.patientId == user.id).toList();
  }

  /// Returns all sessions where [user] is the doctor.
  /// Per Ironclad Rule 1: doctors are identified by role on UserModel, not a
  /// separate DoctorProfile.
  static List<ChatSessionModel> getDoctorSessions(
    UserModel user,
    List<ChatSessionModel> sessions,
  ) {
    assert(user.isDoctor, 'getDoctorSessions called with a non-doctor user');
    return sessions.where((s) => s.doctorId == user.id).toList();
  }

  /// Returns all sessions for any user, whether patient or doctor.
  static List<ChatSessionModel> getAllUserSessions(
    UserModel user,
    List<ChatSessionModel> sessions,
  ) {
    return sessions
        .where((s) => s.patientId == user.id || s.doctorId == user.id)
        .toList();
  }

  // ── Chat: Session → Messages ──────────────────────────────────────────────────

  /// Filters a flat message list to only those belonging to [session].
  /// In production, prefer streaming messages directly via [MessageRepository].
  static List<MessageModel> getSessionMessages(
    ChatSessionModel session,
    List<MessageModel> messages,
  ) {
    return messages
        .where((m) => m.sessionId == session.id)
        .toList()
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
  }

  /// Returns unread messages in a session that were NOT sent by [viewerId].
  static List<MessageModel> getUnreadMessages(
    ChatSessionModel session,
    List<MessageModel> messages,
    String viewerId,
  ) {
    return messages
        .where((m) =>
            m.sessionId == session.id &&
            !m.isRead &&
            m.senderId != viewerId)
        .toList();
  }

  // ── Chat: Doctor lookup (from cached user list) ────────────────────────────────

  /// Resolves a doctor [UserModel] from a pre-fetched user list by their ID.
  /// Use [UserRepository.getDoctors()] to fetch the list.
  static UserModel? getDoctorById(
    String doctorId,
    List<UserModel> users,
  ) {
    try {
      return users.firstWhere(
        (u) => u.id == doctorId && u.isDoctor,
      );
    } catch (_) {
      return null;
    }
  }
}
