import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_text_styles.dart';
import '../../services/firestore_service.dart';
import '../../models/contact_model.dart';

class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key});

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _relationshipController = TextEditingController();

  bool _isEmergencyContact = false;
  String? _editingContactId;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _relationshipController.dispose();
    super.dispose();
  }

  void _showAddContactDialog() {
    _clearForm();
    showDialog(
      context: context,
      builder: (context) => _ContactForm(
        nameController: _nameController,
        phoneController: _phoneController,
        emailController: _emailController,
        relationshipController: _relationshipController,
        isEmergencyContact: _isEmergencyContact,
        onEmergencyContactChanged: (value) {
          setState(() {
            _isEmergencyContact = value;
          });
        },
        onSave: () => _saveContact(),
      ),
    );
  }

  void _showEditContactDialog(ContactModel contact) {
    _editingContactId = contact.id;
    _nameController.text = contact.name;
    _phoneController.text = contact.phoneNumber;
    _emailController.text = contact.email ?? '';
    _relationshipController.text = contact.relationship ?? '';
    _isEmergencyContact = contact.isEmergencyContact;

    showDialog(
      context: context,
      builder: (context) => _ContactForm(
        nameController: _nameController,
        phoneController: _phoneController,
        emailController: _emailController,
        relationshipController: _relationshipController,
        isEmergencyContact: _isEmergencyContact,
        onEmergencyContactChanged: (value) {
          setState(() {
            _isEmergencyContact = value;
          });
        },
        onSave: () => _saveContact(),
      ),
    );
  }

  Future<void> _saveContact() async {
    if (_nameController.text.trim().isEmpty ||
        _phoneController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Name and phone are required')),
      );
      return;
    }

    try {
      final userId = 'current_user_id'; // Get from auth service

      if (_editingContactId != null) {
        // Update existing contact
        final contact = ContactModel(
          id: _editingContactId!,
          userId: userId,
          name: _nameController.text.trim(),
          phoneNumber: _phoneController.text.trim(),
          email: _emailController.text.trim().isEmpty
              ? null
              : _emailController.text.trim(),
          relationship: _relationshipController.text.trim().isEmpty
              ? null
              : _relationshipController.text.trim(),
          isEmergencyContact: _isEmergencyContact,
          createdAt: DateTime.now(),
        );
        await _firestoreService.updateContact(contact);
      } else {
        // Create new contact
        final contact = ContactModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          userId: userId,
          name: _nameController.text.trim(),
          phoneNumber: _phoneController.text.trim(),
          email: _emailController.text.trim().isEmpty
              ? null
              : _emailController.text.trim(),
          relationship: _relationshipController.text.trim().isEmpty
              ? null
              : _relationshipController.text.trim(),
          isEmergencyContact: _isEmergencyContact,
          createdAt: DateTime.now(),
        );
        await _firestoreService.createContact(contact);
      }

      if (!mounted) return;
      Navigator.of(context).pop();
      _clearForm();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Contact saved successfully')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving contact: $e')),
      );
    }
  }

  Future<void> _deleteContact(String contactId) async {
    try {
      await _firestoreService.deleteContact(contactId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Contact deleted')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error deleting contact: $e')),
      );
    }
  }

  void _clearForm() {
    _editingContactId = null;
    _nameController.clear();
    _phoneController.clear();
    _emailController.clear();
    _relationshipController.clear();
    _isEmergencyContact = false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency Contacts'),
        backgroundColor: AppColors.primary,
      ),
      body: Column(
        children: [
          // Emergency contacts section
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Text(
              'Emergency Contacts',
              style: AppTextStyles.headlineSmall(context),
            ),
          ),
          SizedBox(
            height: 150,
            child: StreamBuilder<List<ContactModel>>(
              stream: _firestoreService.getEmergencyContacts('current_user_id'),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('Error loading contacts'));
                }

                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final contacts = snapshot.data!;

                if (contacts.isEmpty) {
                  return const Center(
                    child: Text('No emergency contacts added'),
                  );
                }

                return ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  itemCount: contacts.length,
                  itemBuilder: (context, index) {
                    final contact = contacts[index];
                    return _EmergencyContactCard(
                      contact: contact,
                      onEdit: () => _showEditContactDialog(contact),
                      onDelete: () => _deleteContact(contact.id),
                    );
                  },
                );
              },
            ),
          ),
          const Divider(height: 32),
          // All contacts section
          Expanded(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Text(
                    'All Contacts',
                    style: AppTextStyles.headlineSmall(context),
                  ),
                ),
                Expanded(
                  child: StreamBuilder<List<ContactModel>>(
                    stream: _firestoreService.getUserContacts('current_user_id'),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return const Center(child: Text('Error loading contacts'));
                      }

                      if (!snapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final contacts = snapshot.data!;

                      if (contacts.isEmpty) {
                        return const Center(
                          child: Text('No contacts added yet'),
                        );
                      }

                      return ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                        itemCount: contacts.length,
                        itemBuilder: (context, index) {
                          final contact = contacts[index];
                          return _ContactCard(
                            contact: contact,
                            onEdit: () => _showEditContactDialog(contact),
                            onDelete: () => _deleteContact(contact.id),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddContactDialog,
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _EmergencyContactCard extends StatelessWidget {
  final ContactModel contact;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _EmergencyContactCard({
    required this.contact,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      margin: const EdgeInsets.only(right: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.danger.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.danger.withOpacity(0.3)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            backgroundColor: AppColors.danger,
            child: Text(
              contact.name[0].toUpperCase(),
              style: const TextStyle(color: Colors.white),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            contact.name,
            style: AppTextStyles.bodyMedium(context),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Icon(
            Icons.phone,
            color: AppColors.danger,
            size: 20,
          ),
        ],
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  final ContactModel contact;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ContactCard({
    required this.contact,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: contact.isEmergencyContact
              ? AppColors.danger
              : AppColors.primary,
          child: Text(
            contact.name[0].toUpperCase(),
            style: const TextStyle(color: Colors.white),
          ),
        ),
        title: Text(contact.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(contact.phoneNumber),
            if (contact.relationship != null) Text(contact.relationship!),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (contact.isEmergencyContact)
              const Icon(Icons.star, color: AppColors.danger, size: 16),
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: onEdit,
            ),
            IconButton(
              icon: const Icon(Icons.delete),
              color: AppColors.danger,
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}

class _ContactForm extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController phoneController;
  final TextEditingController emailController;
  final TextEditingController relationshipController;
  final bool isEmergencyContact;
  final Function(bool) onEmergencyContactChanged;
  final VoidCallback onSave;

  const _ContactForm({
    required this.nameController,
    required this.phoneController,
    required this.emailController,
    required this.relationshipController,
    required this.isEmergencyContact,
    required this.onEmergencyContactChanged,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Contact'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Name *'),
            ),
            TextField(
              controller: phoneController,
              decoration: const InputDecoration(labelText: 'Phone *'),
              keyboardType: TextInputType.phone,
            ),
            TextField(
              controller: emailController,
              decoration: const InputDecoration(labelText: 'Email'),
              keyboardType: TextInputType.emailAddress,
            ),
            TextField(
              controller: relationshipController,
              decoration: const InputDecoration(labelText: 'Relationship'),
            ),
            CheckboxListTile(
              title: const Text('Emergency Contact'),
              value: isEmergencyContact,
              onChanged: (value) => onEmergencyContactChanged(value ?? false),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: onSave,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
