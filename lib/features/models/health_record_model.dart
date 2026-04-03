class HealthRecordModel {
  final String id;
  final String userId;
  final List<String> visitIds;
  final List<String> medicationIds;
  final List<String> vaccinationIds;
  final List<String> labResultIds;
  final List<String> imagingResultIds;
  final List<String> diagnosisIds;
  final List<String> allergyIds;
  final List<String> surgeryIds;
  final List<String> alertIds;
  final DateTime createdAt;

  HealthRecordModel({
    required this.id,
    required this.userId,
    required this.visitIds,
    required this.medicationIds,
    required this.vaccinationIds,
    required this.labResultIds,
    required this.imagingResultIds,
    required this.diagnosisIds,
    required this.allergyIds,
    required this.surgeryIds,
    required this.alertIds,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'createdAt': createdAt.toIso8601String(),
      'visitIds': visitIds,
      'medicationIds': medicationIds,
      'vaccinationIds': vaccinationIds,
      'labResultIds': labResultIds,
      'imagingResultIds': imagingResultIds,
      'diagnosisIds': diagnosisIds,
      'allergyIds': allergyIds,
      'surgeryIds': surgeryIds,
      'alertIds': alertIds,
    };
  }

  factory HealthRecordModel.fromMap(String id, Map<String, dynamic> map) {
    return HealthRecordModel(
      id: id,
      userId: map['userId'] ?? '',
      createdAt: map['createdAt'] != null ? DateTime.parse(map['createdAt']) : DateTime.now(),
      visitIds: List<String>.from(map['visitIds'] ?? []),
      medicationIds: List<String>.from(map['medicationIds'] ?? []),
      vaccinationIds: List<String>.from(map['vaccinationIds'] ?? []),
      labResultIds: List<String>.from(map['labResultIds'] ?? []),
      imagingResultIds: List<String>.from(map['imagingResultIds'] ?? []),
      diagnosisIds: List<String>.from(map['diagnosisIds'] ?? []),
      allergyIds: List<String>.from(map['allergyIds'] ?? []),
      surgeryIds: List<String>.from(map['surgeryIds'] ?? []),
      alertIds: List<String>.from(map['alertIds'] ?? []),
    );
  }
}
