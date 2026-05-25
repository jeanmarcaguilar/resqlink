import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_text_styles.dart';
import '../../services/firestore_service.dart';
import '../../models/medical_profile_model.dart';

class MedicalProfileScreen extends StatefulWidget {
  const MedicalProfileScreen({super.key});

  @override
  State<MedicalProfileScreen> createState() => _MedicalProfileScreenState();
}

class _MedicalProfileScreenState extends State<MedicalProfileScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final _formKey = GlobalKey<FormState>();
  final _bloodTypeController = TextEditingController();
  final _allergiesController = TextEditingController();
  final _medicationsController = TextEditingController();
  final _conditionsController = TextEditingController();
  final _emergencyContactNameController = TextEditingController();
  final _emergencyContactPhoneController = TextEditingController();
  final _insuranceProviderController = TextEditingController();
  final _insuranceNumberController = TextEditingController();
  final _doctorNameController = TextEditingController();
  final _doctorPhoneController = TextEditingController();
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();

  MedicalProfileModel? _profile;
  bool _isLoading = true;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final profile = await _firestoreService.getMedicalProfile('current_user_id');
      setState(() {
        _profile = profile;
        _isLoading = false;
        if (profile != null) {
          _populateForm(profile);
        }
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _populateForm(MedicalProfileModel profile) {
    _bloodTypeController.text = profile.bloodType.name;
    _allergiesController.text = profile.allergies.join(', ');
    _medicationsController.text = profile.medications.map((m) => m.name).join(', ');
    _conditionsController.text = profile.medicalConditions.join(', ');
    _emergencyContactNameController.text = profile.emergencyContactName ?? '';
    _emergencyContactPhoneController.text = profile.emergencyContactPhone ?? '';
    _insuranceProviderController.text = profile.insuranceProvider ?? '';
    _insuranceNumberController.text = profile.insuranceNumber ?? '';
    _doctorNameController.text = profile.doctorName ?? '';
    _doctorPhoneController.text = profile.doctorPhone ?? '';
    _weightController.text = profile.weight?.toString() ?? '';
    _heightController.text = profile.height?.toString() ?? '';
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final profile = MedicalProfileModel(
        id: _profile?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        userId: 'current_user_id',
        bloodType: BloodType.values.firstWhere(
          (e) => e.name == _bloodTypeController.text,
          orElse: () => BloodType.unknown,
        ),
        allergies: _allergiesController.text
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(),
        medications: _medicationsController.text
            .split(',')
            .map((e) => Medication(name: e.trim()))
            .where((m) => m.name.isNotEmpty)
            .toList(),
        medicalConditions: _conditionsController.text
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(),
        emergencyContactName: _emergencyContactNameController.text.trim().isEmpty
            ? null
            : _emergencyContactNameController.text.trim(),
        emergencyContactPhone: _emergencyContactPhoneController.text.trim().isEmpty
            ? null
            : _emergencyContactPhoneController.text.trim(),
        insuranceProvider: _insuranceProviderController.text.trim().isEmpty
            ? null
            : _insuranceProviderController.text.trim(),
        insuranceNumber: _insuranceNumberController.text.trim().isEmpty
            ? null
            : _insuranceNumberController.text.trim(),
        doctorName: _doctorNameController.text.trim().isEmpty
            ? null
            : _doctorNameController.text.trim(),
        doctorPhone: _doctorPhoneController.text.trim().isEmpty
            ? null
            : _doctorPhoneController.text.trim(),
        weight: _weightController.text.trim().isEmpty
            ? null
            : double.tryParse(_weightController.text.trim()),
        height: _heightController.text.trim().isEmpty
            ? null
            : double.tryParse(_heightController.text.trim()),
        createdAt: _profile?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      if (_profile == null) {
        await _firestoreService.createMedicalProfile(profile);
      } else {
        await _firestoreService.updateMedicalProfile(profile);
      }

      if (!mounted) return;

      setState(() {
        _profile = profile;
        _isEditing = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Medical profile saved')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving profile: $e')),
      );
    }
  }

  void _showQRCode() {
    if (_profile == null) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Medical QR Code'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            QrImageView(
              data: _profile!.qrCodeData ?? _profile!.id,
              version: QrVersions.auto,
              size: 200.0,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Scan to access medical information',
              style: AppTextStyles.bodySmall(context),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _bloodTypeController.dispose();
    _allergiesController.dispose();
    _medicationsController.dispose();
    _conditionsController.dispose();
    _emergencyContactNameController.dispose();
    _emergencyContactPhoneController.dispose();
    _insuranceProviderController.dispose();
    _insuranceNumberController.dispose();
    _doctorNameController.dispose();
    _doctorPhoneController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Medical Profile'),
        backgroundColor: AppColors.primary,
        actions: [
          if (_profile != null)
            IconButton(
              icon: const Icon(Icons.qr_code),
              onPressed: _showQRCode,
            ),
          IconButton(
            icon: Icon(_isEditing ? Icons.save : Icons.edit),
            onPressed: () {
              if (_isEditing) {
                _saveProfile();
              } else {
                setState(() {
                  _isEditing = true;
                });
              }
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _isEditing
              ? _buildEditForm()
              : _buildViewMode(),
    );
  }

  Widget _buildViewMode() {
    if (_profile == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.medical_services_outlined,
              size: 64,
              color: AppColors.textHint,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'No Medical Profile',
              style: AppTextStyles.headlineMedium(context),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Create your medical profile for emergencies',
              style: AppTextStyles.bodyMedium(context).copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _isEditing = true;
                });
              },
              child: const Text('Create Profile'),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _InfoCard(
            icon: Icons.bloodtype,
            title: 'Blood Type',
            value: _profile!.bloodType.name.toUpperCase(),
            color: AppColors.danger,
          ),
          _InfoCard(
            icon: Icons.warning,
            title: 'Allergies',
            value: _profile!.allergies.isEmpty
                ? 'None'
                : _profile!.allergies.join(', '),
            color: AppColors.warning,
          ),
          _InfoCard(
            icon: Icons.medication,
            title: 'Medications',
            value: _profile!.medications.isEmpty
                ? 'None'
                : _profile!.medications.map((m) => m.name).join(', '),
            color: AppColors.primary,
          ),
          _InfoCard(
            icon: Icons.sick,
            title: 'Medical Conditions',
            value: _profile!.medicalConditions.isEmpty
                ? 'None'
                : _profile!.medicalConditions.join(', '),
            color: AppColors.accent,
          ),
          if (_profile!.emergencyContactName != null)
            _InfoCard(
              icon: Icons.contact_phone,
              title: 'Emergency Contact',
              value:
                  '${_profile!.emergencyContactName} - ${_profile!.emergencyContactPhone}',
              color: AppColors.success,
            ),
          if (_profile!.weight != null || _profile!.height != null)
            _InfoCard(
              icon: Icons.monitor_weight,
              title: 'Physical',
              value:
                  '${_profile!.weight ?? 'N/A'} kg, ${_profile!.height ?? 'N/A'} cm',
              color: AppColors.secondary,
            ),
        ],
      ),
    );
  }

  Widget _buildEditForm() {
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            DropdownButtonFormField<BloodType>(
              value: BloodType.values.firstWhere(
                (e) => e.name == _bloodTypeController.text,
                orElse: () => BloodType.unknown,
              ),
              decoration: const InputDecoration(labelText: 'Blood Type'),
              items: BloodType.values.map((type) {
                return DropdownMenuItem(
                  value: type,
                  child: Text(type.name.toUpperCase()),
                );
              }).toList(),
              onChanged: (value) {
                _bloodTypeController.text = value!.name;
              },
            ),
            TextFormField(
              controller: _allergiesController,
              decoration: const InputDecoration(
                labelText: 'Allergies (comma separated)',
                helperText: 'e.g., Penicillin, Peanuts, Latex',
              ),
            ),
            TextFormField(
              controller: _medicationsController,
              decoration: const InputDecoration(
                labelText: 'Medications (comma separated)',
                helperText: 'e.g., Aspirin, Lisinopril',
              ),
            ),
            TextFormField(
              controller: _conditionsController,
              decoration: const InputDecoration(
                labelText: 'Medical Conditions (comma separated)',
                helperText: 'e.g., Diabetes, Asthma',
              ),
            ),
            TextFormField(
              controller: _emergencyContactNameController,
              decoration: const InputDecoration(labelText: 'Emergency Contact Name'),
            ),
            TextFormField(
              controller: _emergencyContactPhoneController,
              decoration: const InputDecoration(labelText: 'Emergency Contact Phone'),
              keyboardType: TextInputType.phone,
            ),
            TextFormField(
              controller: _weightController,
              decoration: const InputDecoration(labelText: 'Weight (kg)'),
              keyboardType: TextInputType.number,
            ),
            TextFormField(
              controller: _heightController,
              decoration: const InputDecoration(labelText: 'Height (cm)'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: AppSpacing.xl),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      setState(() {
                        _isEditing = false;
                        if (_profile != null) _populateForm(_profile!);
                      });
                    },
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _saveProfile,
                    child: const Text('Save'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  const _InfoCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.bodySmall(context).copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    value,
                    style: AppTextStyles.bodyMedium(context).copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
