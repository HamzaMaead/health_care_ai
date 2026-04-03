

class MedicalFileModel {
  final String id;
  final String profileId;
  final String title;
  final String subtitle; // e.g., Date
  final String status; // e.g., 'مرفق'
  final String type; // pdf, image, etc.
  final String url;

  MedicalFileModel({
    required this.id,
    required this.profileId,
    required this.title,
    required this.subtitle,
    required this.status,
    required this.type,
    required this.url,
  });

  Map<String, dynamic> toMap() {
    return {
      'profileId': profileId,
      'title': title,
      'subtitle': subtitle,
      'status': status,
      'type': type,
      'url': url,
    };
  }

  factory MedicalFileModel.fromMap(String id, Map<String, dynamic> map) {
    try {
      return MedicalFileModel(
        id: id,
        profileId: map['profileId'] ?? '',
        title: map['title'] ?? '',
        subtitle: map['subtitle'] ?? '',
        status: map['status'] ?? 'مرفق',
        type: map['type'] ?? 'pdf',
        url: map['url'] ?? '',
      );
    } catch (e) {
      return MedicalFileModel(
        id: id,
        profileId: map['profileId'] ?? '',
        title: 'خطأ تشفير',
        subtitle: '',
        status: 'Error',
        type: 'unknown',
        url: '',
      );
    }
  }
}
