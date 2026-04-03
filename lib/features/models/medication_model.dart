

class MedicationModel {
  final String id;
  final String healthRecordId;
  final String name;
  final String dosage;
  final String frequency;
  final String notes;

  MedicationModel({
    required this.id,
    required this.healthRecordId,
    required this.name,
    required this.dosage,
    required this.frequency,
    required this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'healthRecordId': healthRecordId,
      'name': name,
      'dosage': dosage,
      'frequency': frequency,
      'notes': notes,
    };
  }

  factory MedicationModel.fromMap(String id, Map<String, dynamic> map) {
    try {
      return MedicationModel(
        id: id,
        healthRecordId: map['healthRecordId'] ?? '',
        name: map['name'] ?? 'غير معروف',
        dosage: map['dosage'] ?? '-',
        frequency: map['frequency'] ?? '-',
        notes: map['notes'] ?? '',
      );
    } catch (e) {
      return MedicationModel(
        id: id,
        healthRecordId: map['healthRecordId'] ?? '',
        name: 'بيانات مشفرة',
        dosage: '-',
        frequency: '-',
        notes: 'تعذر فك التشفير',
      );
    }
  }
}
