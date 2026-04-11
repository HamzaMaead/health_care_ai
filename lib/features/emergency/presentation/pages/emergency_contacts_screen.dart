import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/medical_card.dart';
import '../../../../core/utils/input_validators.dart';
import '../../../../core/providers/emergency_contacts_provider.dart';
import '../../../../core/providers/profile_provider.dart';
import '../../../models/emergency_contact_model.dart';

class EmergencyContactsScreen extends StatefulWidget {
  const EmergencyContactsScreen({super.key});

  @override
  State<EmergencyContactsScreen> createState() =>
      _EmergencyContactsScreenState();
}

class _EmergencyContactsScreenState extends State<EmergencyContactsScreen> {
  bool _sendAutoNotification = true;

  @override
  void initState() {
    super.initState();
    // Contacts are loaded by the provider automatically
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('جهات اتصال الطوارئ'),
        backgroundColor: AppTheme.azureBlue,
        foregroundColor: Colors.white,
      ),
      body: Consumer<EmergencyContactsProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          final contacts = provider.contacts;
          return Column(
            children: [
              _buildSettingsHeader(context),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16.0),
                  itemCount: contacts.length,
                  itemBuilder: (context, index) {
                    return _buildContactCard(context, contacts[index], index);
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'emergency_contacts_add_fab',
        onPressed: () {
          _showAddEditContactDialog(context);
        },
        backgroundColor: AppTheme.azureBlue,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add),
        label: const Text('إضافة جهة اتصال'),
      ),
    );
  }

  Widget _buildSettingsHeader(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SwitchListTile(
            title: const Text(
              'إرسال إشعار تلقائي',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: const Text(
              'إرسال رسالة نصية تلقائية لجهات الاتصال عند تنشيط وضع الطوارئ أو مشاركة رمز الوصول.',
              style: TextStyle(fontSize: 12),
            ),
            value: _sendAutoNotification,
            activeColor: AppTheme.azureBlue,
            onChanged: (value) {
              setState(() {
                _sendAutoNotification = value;
              });
            },
          ),
          const Divider(),
          const Text(
            'سيتم الاتصال بجهة الاتصال الأساسية أولاً في حالات الطوارئ.',
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildContactCard(BuildContext context, EmergencyContactModel contact, int index) {
    // Only the first one is primary in our logic here for display purposes 
    final isPrimary = index == 0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: MedicalCard(
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  backgroundColor: isPrimary
                      ? AppTheme.softCrimson.withOpacity(0.1)
                      : Colors.grey.shade100,
                  radius: 24,
                  child: Icon(
                    Icons.person,
                    color: isPrimary ? AppTheme.softCrimson : Colors.grey,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            contact.name,
                            style: Theme.of(
                              context,
                            ).textTheme.displayLarge?.copyWith(fontSize: 18),
                          ),
                          if (isPrimary) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.softCrimson.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppTheme.softCrimson.withOpacity(0.3),
                                ),
                              ),
                              child: const Text(
                                'أساسي',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: AppTheme.softCrimson,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${contact.relation} | الأولوية: ${index + 1}',
                      ),
                      const SizedBox(height: 4),
                      Text(
                        contact.phone,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: AppTheme.azureBlue),
                      onPressed: () =>
                          _showAddEditContactDialog(context, contact: contact),
                      constraints: const BoxConstraints(),
                      padding: const EdgeInsets.all(4),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            return AlertDialog(
                              title: const Text('تأكيد الحذف'),
                              content: const Text(
                                'هل أنت متأكد أنك تريد حذف جهة الاتصال هذه؟',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(context).pop(),
                                  child: const Text(
                                    'إلغاء',
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                ),
                                ElevatedButton(
                                  onPressed: () {
                                    Navigator.of(context).pop();
                                    context.read<EmergencyContactsProvider>().deleteContact(contact.id);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'تم حذف جهة الاتصال بنجاح',
                                        ),
                                      ),
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red,
                                    foregroundColor: Colors.white,
                                  ),
                                  child: const Text('حذف'),
                                ),
                              ],
                            );
                          },
                        );
                      },
                      constraints: const BoxConstraints(),
                      padding: const EdgeInsets.all(4),
                    ),
                  ],
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.softCrimson,
                      side: const BorderSide(color: AppTheme.softCrimson),
                    ),
                    icon: const Icon(Icons.phone),
                    label: const Text(
                      'اتصال سريع',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    onPressed: () async {
                      final url = Uri(
                        scheme: 'tel',
                        path: contact.phone,
                      );
                      if (await canLaunchUrl(url)) {
                        await launchUrl(url);
                      } else {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('لا يمكن إجراء الاتصال بهذا الرقم'),
                            ),
                          );
                        }
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showAddEditContactDialog(
    BuildContext context, {
    EmergencyContactModel? contact,
  }) {
    final isEditing = contact != null;
    final formKey = GlobalKey<FormState>();

    final TextEditingController nameController = TextEditingController(
      text: isEditing ? contact.name : '',
    );
    final TextEditingController phoneController = TextEditingController(
      text: isEditing ? contact.phone : '',
    );
    final TextEditingController relationController = TextEditingController(
      text: isEditing ? contact.relation : '',
    );

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(isEditing ? 'تعديل جهة اتصال' : 'إضافة جهة اتصال'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'الاسم',
                          border: OutlineInputBorder(),
                        ),
                        validator: (val) =>
                            InputValidators.validateRequired(val, 'الاسم'),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: phoneController,
                        decoration: const InputDecoration(
                          labelText: 'رقم الهاتف',
                          border: OutlineInputBorder(),
                          suffixIcon: Icon(Icons.contact_phone),
                        ),
                        keyboardType: TextInputType.phone,
                        validator: InputValidators.validatePhone,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: relationController,
                        decoration: const InputDecoration(
                          labelText: 'صلة القرابة',
                          border: OutlineInputBorder(),
                        ),
                        validator: (val) => InputValidators.validateRequired(
                          val,
                          'صلة القرابة',
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'إلغاء',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (formKey.currentState!.validate()) {
                      final currentProfile = context.read<ProfileProvider>().currentProfile;
                      if (currentProfile == null) return;
                      
                      final newContact = EmergencyContactModel(
                        id: isEditing ? contact.id : 'ec_${DateTime.now().millisecondsSinceEpoch}',
                        userId: currentProfile.id,
                        name: nameController.text.trim(),
                        phone: phoneController.text.trim(),
                        relation: relationController.text.trim(),
                      );
                      
                      if (isEditing) {
                        await context.read<EmergencyContactsProvider>().updateContact(newContact);
                      } else {
                        await context.read<EmergencyContactsProvider>().addContact(newContact);
                      }

                      if (context.mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              isEditing
                                  ? 'تم تحديث جهة الاتصال'
                                  : 'تمت إضافة جهة الاتصال',
                            ),
                          ),
                        );
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.azureBlue,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('حفظ'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
