import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/utils/input_validators.dart';
import '../../../../core/widgets/searchable_dropdown.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/reminders_provider.dart';
import '../../../../core/providers/health_record_provider.dart';
import '../../../../core/providers/measurements_provider.dart';
import '../../../models/user_repository.dart';
import '../../../models/reference_data_repository.dart';
import '../../../models/user_model.dart';
import '../../../../core/utils/app_logger.dart';

class AddReminderScreen extends StatefulWidget {
  final bool isEditing;
  final Map<String, dynamic>? initialData;

  const AddReminderScreen({super.key, this.isEditing = false, this.initialData});

  @override
  State<AddReminderScreen> createState() => _AddReminderScreenState();
}

class _AddReminderScreenState extends State<AddReminderScreen> {
  final _formKey = GlobalKey<FormState>();
  String _selectedType = 'medication';
  String _selectedFrequency = 'يومياً';
  TimeOfDay _selectedTime = TimeOfDay.now();
  bool _isLoading = false;
  
  // Custom states for fields
  DateTime _date = DateTime.now();

  // State variables for capturing specific dropdown/searchable values
  String? _medicationName;
  String? _measurementType;
  String? _testName;
  String? _vaccineName;
  String? _doctorName;
  String? _clinicName;
  String? _labName;
  String? _notes;

  List<String> _medicationNames = [];
  List<String> _doctorNames = [];
  List<String> _clinicNames = [];
  List<String> _labNames = [];
  List<String> _vaccineNames = [];
  List<String> _frequencies = ['يومياً', 'أسبوعياً', 'شهرياً'];
  bool _isDataLoading = true;

  final _refRepo = ReferenceDataRepository();
  final _userRepo = UserRepository();

  @override
  void initState() {
    super.initState();
    _loadReferenceData();
    if (widget.isEditing && widget.initialData != null) {
      final data = widget.initialData!;
      
      String mappedType = 'medication';
      if (data['type'] == 'المواعيد') mappedType = 'appointment';
      if (data['type'] == 'القياسات') mappedType = 'measurement';
      if (data['type'] == 'التحاليل') mappedType = 'lab_test';
      if (data['type'] == 'التطعيمات') mappedType = 'vaccination';

      _selectedType = mappedType;
      
      if (data.containsKey('frequency')) _selectedFrequency = data['frequency'];
      if (data.containsKey('notes')) _notes = data['notes'];
      
      if (_selectedType == 'medication') {
        _medicationName = data['rawTitle'] ?? data['title'];
      } else if (_selectedType == 'appointment') {
        _doctorName = data['doctorName'];
        _clinicName = data['clinicName'];
      } else if (_selectedType == 'measurement') {
        _measurementType = data['measurementType'];
      } else if (_selectedType == 'lab_test') {
        _testName = data['testName'];
        _labName = data['labName'];
      } else if (_selectedType == 'vaccination') {
        _vaccineName = data['vaccineName'];
      }
    }
  }

  Future<void> _loadReferenceData() async {
    try {
      final results = await Future.wait([
        _refRepo.getMedicationNames(),
        _userRepo.getDoctors(),
        _refRepo.getClinicNames(),
        _refRepo.getLabNames(),
        _refRepo.getVaccineNames(),
        _refRepo.getFrequencies(),
      ]);

      if (mounted) {
        setState(() {
          _medicationNames = results[0] as List<String>;
          _doctorNames = (results[1] as List<UserModel>).map((u) => u.name).toList();
          _clinicNames = results[2] as List<String>;
          _labNames = results[3] as List<String>;
          _vaccineNames = results[4] as List<String>;
          _frequencies = results[5] as List<String>;
          _isDataLoading = false;
        });
      }
    } catch (e) {
      AppLogger.error('Error loading reference data for reminders', e);
      if (mounted) setState(() => _isDataLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(widget.isEditing ? 'تعديل التذكير' : 'إضافة تذكير جديد', style: const TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_forward, color: Colors.black),
          onPressed: () => context.pop(),
        ),
      ),
      body: _isDataLoading 
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
            Text('نوع التذكير', style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 16)),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildTypeCard('دواء', Icons.medication, 'medication', Colors.red),
                  const SizedBox(width: 12),
                  _buildTypeCard('موعد', Icons.calendar_month, 'appointment', Colors.orange),
                  const SizedBox(width: 12),
                  _buildTypeCard('قياس', Icons.water_drop, 'measurement', AppTheme.azureBlue),
                  const SizedBox(width: 12),
                  _buildTypeCard('فحص مخبري', Icons.science, 'lab_test', Colors.purple),
                  const SizedBox(width: 12),
                  _buildTypeCard('تطعيم', Icons.vaccines, 'vaccination', Colors.teal),
                ],
              ),
            ),
            const SizedBox(height: 32),
            
            if (_selectedType == 'medication') ..._buildMedicationFields(),
            if (_selectedType == 'appointment') ..._buildAppointmentFields(),
            if (_selectedType == 'measurement') ..._buildMeasurementFields(),
            if (_selectedType == 'lab_test') ..._buildLabTestFields(),
            if (_selectedType == 'vaccination') ..._buildVaccinationFields(),
            
            const SizedBox(height: 24),
            Text('ملاحظات (اختياري)', style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 8),
            TextFormField(
              maxLines: 3,
              initialValue: _notes,
              decoration: InputDecoration(
                hintText: 'أضف أي ملاحظات هنا...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onChanged: (val) => _notes = val,
            ),

            const SizedBox(height: 48),

            ElevatedButton(
              onPressed: _isLoading ? null : () {
                if (_formKey.currentState!.validate()) {
                  _saveReminder(context);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.emeraldGreen,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isLoading 
                  ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : Text(widget.isEditing ? 'حفظ التعديلات' : 'حفظ التذكير', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveReminder(BuildContext context) async {
    setState(() => _isLoading = true);
    
    String mappedType = 'الأدوية';
    String title = '';

    if (_selectedType == 'appointment') {
      mappedType = 'المواعيد';
      title = 'موعد مع ${_doctorName ?? ''}';
    } else if (_selectedType == 'measurement') {
      mappedType = 'القياسات';
      title = 'قياس ${_measurementType ?? ''}';
    } else if (_selectedType == 'lab_test') {
      mappedType = 'التحاليل';
      title = 'فحص ${_testName ?? ''}';
    } else if (_selectedType == 'vaccination') {
      mappedType = 'التطعيمات';
      title = 'تطعيم ${_vaccineName ?? ''}';
    } else {
      title = 'تناول ${_medicationName ?? ''}';
    }

    final combinedDate = DateTime(
      _date.year,
      _date.month,
      _date.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    final newRecord = {
      'id': widget.isEditing && widget.initialData != null ? widget.initialData!['id'] : 'rem_${DateTime.now().millisecondsSinceEpoch}',
      'title': title,
      'subtitle': _notes ?? '',
      'time': _selectedTime.format(context),
      'type': mappedType,
      'status': 'upcoming',
      'frequency': _selectedFrequency,
      'date': combinedDate.toIso8601String(),
      'notes': _notes ?? '',
    };

    if (_selectedType == 'medication') {
      newRecord['rawTitle'] = _medicationName ?? '';
      newRecord['dose'] = ''; 
    } else if (_selectedType == 'appointment') {
      newRecord['doctorName'] = _doctorName ?? '';
      newRecord['clinicName'] = _clinicName ?? '';
    } else if (_selectedType == 'measurement') {
      newRecord['measurementType'] = _measurementType ?? '';
    } else if (_selectedType == 'lab_test') {
      newRecord['testName'] = _testName ?? '';
      newRecord['labName'] = _labName ?? '';
    } else if (_selectedType == 'vaccination') {
      newRecord['vaccineName'] = _vaccineName ?? '';
      newRecord['doseNumber'] = '';
    }

    try {
      if (widget.isEditing) {
        await context.read<RemindersProvider>().updateReminder(newRecord);
      } else {
        await context.read<RemindersProvider>().addReminder(newRecord);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(widget.isEditing ? 'تم تحديث التذكير بنجاح' : 'تم إضافة التذكير بنجاح')),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(
             content: Text(e.toString().replaceAll('Exception: ', '')),
             backgroundColor: Colors.red,
           ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // --- Dynamic Field Builders ---

  List<Widget> _buildMedicationFields() {
    final hrProvider = Provider.of<HealthRecordProvider>(context, listen: false);
    final Set<String> medSet = {..._medicationNames};
    for (var m in hrProvider.getRecords('medications')) {
      if (m['title'] != null && m['title'].toString().trim().isNotEmpty) {
        medSet.add(m['title'].toString().trim());
      }
    }

    return [
      Text('اسم الدواء', style: Theme.of(context).textTheme.bodyLarge),
      const SizedBox(height: 8),
      SearchableDropdown(
        hintText: 'ابحث عن الدواء أو أدخله يدوياً',
        value: _medicationName,
        items: medSet.toList()..sort(),
        itemAsString: (String item) => item,
        allowAdd: true,
        onChanged: (val) {
          setState(() => _medicationName = val);
        },
        validator: (val) => InputValidators.validateRequired(val, 'اسم الدواء'),
      ),
      const SizedBox(height: 24),
      Text('الجرعة / التعليمات', style: Theme.of(context).textTheme.bodyLarge),
      const SizedBox(height: 8),
      TextFormField(
        decoration: InputDecoration(
          hintText: 'مثال: 500 ملغ، حبة واحدة',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        ),
        validator: (val) => InputValidators.validateRequired(val, 'الجرعة'),
      ),
      const SizedBox(height: 24),
      _buildDateSelector('التاريخ', _date, (date) => setState(() => _date = date)),
      const SizedBox(height: 24),
      _buildTimeSelector(),
      const SizedBox(height: 24),
      _buildFrequencySelector(_frequencies),
    ];
  }

  List<Widget> _buildAppointmentFields() {
    final hrProvider = Provider.of<HealthRecordProvider>(context, listen: false);
    final Set<String> doctorSet = {..._doctorNames};
    for (var v in hrProvider.getRecords('visits')) {
      if (v['title'] != null) {
        String docName = v['title'].toString().trim();
        if (docName.startsWith('زيارة:')) {
          docName = docName.replaceFirst('زيارة:', '').trim();
        }
        if (docName.isNotEmpty) doctorSet.add(docName);
      }
    }

    return [
      Text('اسم الطبيب', style: Theme.of(context).textTheme.bodyLarge),
      const SizedBox(height: 8),
      SearchableDropdown(
        hintText: 'اختر أو أدخل اسم الطبيب',
        value: _doctorName,
        items: doctorSet.toList()..sort(),
        itemAsString: (String item) => item,
        allowAdd: true,
        onChanged: (val) {
          setState(() => _doctorName = val);
        },
        validator: (val) => InputValidators.validateRequired(val, 'اسم الطبيب'),
      ),
      const SizedBox(height: 24),
      Text('اسم العيادة (اختياري)', style: Theme.of(context).textTheme.bodyLarge),
      const SizedBox(height: 8),
      SearchableDropdown(
        hintText: 'اختر أو أدخل اسم العيادة',
        value: _clinicName,
        items: _clinicNames,
        itemAsString: (String item) => item,
        allowAdd: true,
        onChanged: (val) {
          setState(() => _clinicName = val);
        },
      ),
      const SizedBox(height: 24),
      _buildDateSelector('التاريخ', _date, (date) => setState(() => _date = date)),
      const SizedBox(height: 24),
      _buildTimeSelector(),
      const SizedBox(height: 24),
      _buildFrequencySelector(_frequencies),
    ];
  }

  List<Widget> _buildMeasurementFields() {
    final measurementsProvider = Provider.of<MeasurementsProvider>(context, listen: false);
    final Set<String> typeSet = {'ضغط الدم', 'سكر الدم', 'درجة الحرارة', 'الوزن', 'نبض القلب'};
    for (var m in measurementsProvider.allMeasurements) {
      if (m.type.isNotEmpty) typeSet.add(m.type.trim());
    }

    return [
      Text('نوع القياس', style: Theme.of(context).textTheme.bodyLarge),
      const SizedBox(height: 8),
      SearchableDropdown(
        hintText: 'اختر أو أدخل القياس',
        value: _measurementType,
        items: typeSet.toList()..sort(),
        itemAsString: (String item) => item,
        allowAdd: true,
        onChanged: (val) {
          setState(() => _measurementType = val);
        },
        validator: (val) => InputValidators.validateRequired(val, 'نوع القياس'),
      ),
      const SizedBox(height: 24),
      _buildDateSelector('التاريخ', _date, (date) => setState(() => _date = date)),
      const SizedBox(height: 24),
      _buildTimeSelector(),
      const SizedBox(height: 24),
      _buildFrequencySelector(_frequencies),
    ];
  }

  List<Widget> _buildLabTestFields() {
    final hrProvider = Provider.of<HealthRecordProvider>(context, listen: false);
    final Set<String> testSet = {'صورة الدم الكاملة (CBC)', 'فحص السكر', 'الفحص الشامل', 'وظائف كلى', 'وظائف كبد'};
    for (var l in hrProvider.getRecords('lab_results')) {
      if (l['title'] != null && l['title'].toString().trim().isNotEmpty) {
        testSet.add(l['title'].toString().trim());
      }
    }

    return [
      Text('اسم الفحص', style: Theme.of(context).textTheme.bodyLarge),
      const SizedBox(height: 8),
      SearchableDropdown(
        hintText: 'اختر أو أدخل الفحص',
        value: _testName,
        items: testSet.toList()..sort(),
        itemAsString: (String item) => item,
        allowAdd: true,
        onChanged: (val) {
          setState(() => _testName = val);
        },
        validator: (val) => InputValidators.validateRequired(val, 'اسم الفحص'),
      ),
      const SizedBox(height: 24),
      _buildDateSelector('التاريخ', _date, (date) => setState(() => _date = date)),
      const SizedBox(height: 24),
      _buildTimeSelector(),
      const SizedBox(height: 24),
      Text('اسم المختبر (اختياري)', style: Theme.of(context).textTheme.bodyLarge),
      const SizedBox(height: 8),
      SearchableDropdown(
        hintText: 'اختر أو أدخل المختبر',
        value: _labName,
        items: _labNames,
        itemAsString: (String item) => item,
        allowAdd: true,
        onChanged: (val) {
          setState(() => _labName = val);
        },
      ),
      const SizedBox(height: 24),
      _buildFrequencySelector(_frequencies),
    ];
  }

  List<Widget> _buildVaccinationFields() {
    final hrProvider = Provider.of<HealthRecordProvider>(context, listen: false);
    final Set<String> vaccineSet = {..._vaccineNames};
    for (var v in hrProvider.getRecords('vaccinations')) {
      if (v['title'] != null && v['title'].toString().trim().isNotEmpty) {
        vaccineSet.add(v['title'].toString().trim());
      }
    }

    return [
      Text('اسم التطعيم', style: Theme.of(context).textTheme.bodyLarge),
      const SizedBox(height: 8),
      SearchableDropdown(
        hintText: 'اختر أو أدخل التطعيم',
        value: _vaccineName,
        items: vaccineSet.toList()..sort(),
        itemAsString: (String item) => item,
        allowAdd: true,
        onChanged: (val) {
          setState(() => _vaccineName = val);
        },
        validator: (val) => InputValidators.validateRequired(val, 'اسم التطعيم'),
      ),
      const SizedBox(height: 24),
      _buildDateSelector('التاريخ', _date, (date) => setState(() => _date = date)),
      const SizedBox(height: 24),
      _buildTimeSelector(),
      const SizedBox(height: 24),
      _buildFrequencySelector(_frequencies),
      const SizedBox(height: 24),
      Text('رقم الجرعة (اختياري)', style: Theme.of(context).textTheme.bodyLarge),
      const SizedBox(height: 8),
      TextFormField(
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          hintText: 'مثال: 1 ، 2 ...',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        ),
      ),
    ];
  }

  // --- Sub Builder Helper Widgets ---

  Widget _buildTimeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('وقت التذكير', style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: 8),
        InkWell(
          onTap: () async {
            final TimeOfDay? time = await showTimePicker(
              context: context,
              initialTime: _selectedTime,
            );
            if (time != null) {
              setState(() {
                _selectedTime = time;
              });
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade400),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(_selectedTime.format(context), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const Icon(Icons.access_time, color: AppTheme.azureBlue),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFrequencySelector(List<String> options) {
    if (!options.contains(_selectedFrequency)) {
      _selectedFrequency = options.isNotEmpty ? options.first : 'يومياً';
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('التكرار', style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: 8),
        SearchableDropdown(
          hintText: 'اختر التكرار',
          value: _selectedFrequency,
          items: options,
          itemAsString: (String val) => val,
          allowAdd: false, 
          onChanged: (val) {
            if (val != null) setState(() => _selectedFrequency = val);
          },
        ),
      ],
    );
  }

  Widget _buildDateSelector(String label, DateTime? selectedDate, ValueChanged<DateTime> onDateSelected) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: 8),
        InkWell(
          onTap: () async {
            final DateTime? date = await showDatePicker(
              context: context,
              initialDate: selectedDate ?? DateTime.now(),
              firstDate: DateTime(2000),
              lastDate: DateTime(2101),
            );
            if (date != null) {
              onDateSelected(date);
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade400),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  selectedDate != null ? "${selectedDate.year}/${selectedDate.month}/${selectedDate.day}" : 'اختر التاريخ',
                  style: TextStyle(
                    fontSize: 16,
                    color: selectedDate != null ? Colors.black : Colors.grey.shade600,
                  ),
                ),
                const Icon(Icons.calendar_today, color: AppTheme.azureBlue),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTypeCard(String title, IconData icon, String type, Color color) {
    bool isSelected = _selectedType == type;
    bool isDisabled = widget.isEditing && !isSelected;
    
    return GestureDetector(
      onTap: isDisabled ? null : () {
        setState(() {
          _selectedType = type;
        });
      },
      child: Opacity(
        opacity: isDisabled ? 0.4 : 1.0,
        child: Container(
          width: 100,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: isSelected ? color.withValues(alpha: 0.1) : Colors.white,
            border: Border.all(color: isSelected ? color : Colors.grey.shade300, width: isSelected ? 2 : 1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Icon(icon, color: isSelected ? color : Colors.grey.shade600, size: 32),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isSelected ? color : Colors.grey.shade700,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
