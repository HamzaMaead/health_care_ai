import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/utils/app_logger.dart';

class ReferenceDataRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Fetches a list of strings from a specific document in the 'reference_data' collection.
  /// Example: document 'medications' with field 'items' (List<String>)
  Future<List<String>> _getRefList(String documentId, List<String> defaults) async {
    try {
      final doc = await _firestore.collection('reference_data').doc(documentId).get();
      if (doc.exists && doc.data() != null) {
        final data = doc.data()!;
        if (data.containsKey('items')) {
          return List<String>.from(data['items']);
        }
      }
      return defaults;
    } catch (e) {
      AppLogger.warning('Failed to fetch reference data for $documentId: $e');
      return defaults;
    }
  }

  Future<List<String>> getFrequencies() => _getRefList('frequencies', [
    'مرة واحدة',
    'يومياً',
    'مرتين يومياً',
    'ثلاث مرات يومياً',
    'أسبوعياً',
    'شهرياً',
    'عند اللزوم',
  ]);

  Future<List<String>> getMedicationTypes() => _getRefList('medication_types', [
    'أقراص',
    'كبسولات',
    'شراب',
    'حقن',
    'مرهم',
    'بخاخ',
  ]);

  Future<List<String>> getMedicationNames() => _getRefList('medication_names', [
    'باراسيتامول',
    'أيبوبروفين',
    'أموكسيسيلين',
    'أوميبرازول',
    'لوسارتان',
    'ديكساميثازون',
    'ميتافورمين',
  ]);

  Future<List<String>> getClinicNames() => _getRefList('clinics', [
    'عيادة الحياة',
    'مستشفى الشفاء',
    'العيادة التخصصية',
    'المركز الطبي الحديث',
  ]);

  Future<List<String>> getLabNames() => _getRefList('labs', [
    'مختبر البرج',
    'مختبر ألفا',
    'المختبر الإقليمي',
    'مختبر الحياة',
  ]);

  Future<List<String>> getVaccineNames() => _getRefList('vaccines', [
    'كوفيد-19',
    'الإنفلونزا الموسمية',
    'التهاب الكبد ب',
    'الكزاز (التيتانوس)',
    'شلل الأطفال',
  ]);

  Future<List<String>> getDiagnosisNames() => _getRefList('diagnoses', [
    'السكري من النوع الأول',
    'السكري من النوع الثاني',
    'ارتفاع ضغط الدم الشرياني',
    'الربو الشعبي',
    'التهاب المفاصل',
    'فقر الدم (الأنيميا)',
  ]);

  Future<List<String>> getSurgeryNames() => _getRefList('surgeries', [
    'عملية الزائدة الدودية',
    'عملية القسطرة القلبية',
    'عملية استئصال المرارة',
    'عملية انفصال الشبكية',
    'عملية قيصرية',
  ]);

  Future<List<String>> getLabTestNames() => _getRefList('lab_tests', [
    'صورة الدم الكاملة (CBC)',
    'فحص السكر الصائم',
    'فحص السكر التراكمي (HbA1c)',
    'وظائف الكلى',
    'وظائف الكبد',
    'تحليل البول الشامل',
    'اختبار فيروس كورونا (PCR)',
  ]);
}
