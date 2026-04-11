

class AllergyModel {
  final String id;
  final String healthRecordId;
  final String allergen;
  final String type;
  final String severity;
  final String symptoms;
  final DateTime date;
  final String treatment;
  final String doctor;
  final String notes;

  AllergyModel({
    required this.id,
    required this.healthRecordId,
    required this.allergen,
    required this.type,
    required this.severity,
    required this.symptoms,
    required this.date,
    required this.treatment,
    required this.doctor,
    required this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'healthRecordId': healthRecordId,
      'date': date.toIso8601String(),
      'allergen': allergen,
      'type': type,
      'severity': severity,
      'symptoms': symptoms,
      'treatment': treatment,
      'doctor': doctor,
      'notes': notes,
    };
  }

  factory AllergyModel.fromMap(String id, Map<String, dynamic> map) {
    try {
      return AllergyModel(
        id: id,
        healthRecordId: map['healthRecordId'] ?? '',
        date: map['date'] != null ? DateTime.parse(map['date']) : DateTime.now(),
        allergen: map['allergen'] ?? '',
        type: map['type'] ?? '',
        severity: map['severity'] ?? '',
        symptoms: map['symptoms'] ?? '',
        treatment: map['treatment'] ?? '',
        doctor: map['doctor'] ?? 'غير محدد',
        notes: map['notes'] ?? '',
      );
    } catch (e) {
      return AllergyModel(
        id: id,
        healthRecordId: map['healthRecordId'] ?? '',
        date: DateTime.now(),
        allergen: 'خطأ تشفير',
        type: '',
        severity: '',
        symptoms: '',
        treatment: '',
        doctor: 'غير محدد',
        notes: '',
      );
    }
  }
}
