import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_text_styles.dart';
import '../../services/firestore_service.dart';
import '../../models/emergency_model.dart';
import '../../models/user_model.dart';

class ResponderDashboardScreen extends StatefulWidget {
  const ResponderDashboardScreen({super.key});

  @override
  State<ResponderDashboardScreen> createState() =>
      _ResponderDashboardScreenState();
}

class _ResponderDashboardScreenState extends State<ResponderDashboardScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  bool _isOnDuty = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Responder Dashboard'),
        backgroundColor: AppColors.primary,
        actions: [
          Switch(
            value: _isOnDuty,
            onChanged: (value) {
              setState(() {
                _isOnDuty = value;
              });
              _toggleDutyStatus(value);
            },
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          // Status Card
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.all(AppSpacing.md),
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                gradient: _isOnDuty
                    ? AppColors.successGradient
                    : LinearGradient(
                        colors: [Colors.grey[400]!, Colors.grey[600]!],
                      ),
                borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
              ),
              child: Column(
                children: [
                  Icon(
                    _isOnDuty ? Icons.check_circle : Icons.cancel,
                    size: 48,
                    color: Colors.white,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    _isOnDuty ? 'ON DUTY' : 'OFF DUTY',
                    style: AppTextStyles.headlineMedium(context).copyWith(
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _isOnDuty
                        ? 'You will receive emergency alerts'
                        : 'You will not receive emergency alerts',
                    style: AppTextStyles.bodyMedium(context).copyWith(
                      color: Colors.white70,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),

          // Stats Section
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      icon: Icons.assignment,
                      label: 'Assigned',
                      value: '3',
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: _StatCard(
                      icon: Icons.check_circle,
                      label: 'Resolved',
                      value: '12',
                      color: AppColors.success,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: _StatCard(
                      icon: Icons.schedule,
                      label: 'Pending',
                      value: '5',
                      color: AppColors.warning,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Incoming Emergencies
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Text(
                'Incoming Emergencies',
                style: AppTextStyles.headlineSmall(context),
              ),
            ),
          ),

          // Emergency List
          StreamBuilder<List<EmergencyModel>>(
            stream: _firestoreService.getActiveEmergencies(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return SliverToBoxAdapter(
                  child: Center(child: Text('Error: ${snapshot.error}')),
                );
              }

              if (!snapshot.hasData) {
                return const SliverToBoxAdapter(
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              final emergencies = snapshot.data!;

              if (emergencies.isEmpty) {
                return SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.check_circle_outline,
                            size: 64,
                            color: AppColors.success,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            'No Active Emergencies',
                            style: AppTextStyles.headlineMedium(context),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }

              return SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final emergency = emergencies[index];
                    return _EmergencyCard(
                      emergency: emergency,
                      onAccept: () => _acceptEmergency(emergency),
                      onReject: () => _rejectEmergency(emergency),
                    );
                  },
                  childCount: emergencies.length,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _toggleDutyStatus(bool isOnDuty) async {
    try {
      await _firestoreService.updateResponderStatus(
        'current_responder_id',
        isOnDuty,
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating status: $e')),
      );
    }
  }

  Future<void> _acceptEmergency(EmergencyModel emergency) async {
    try {
      final updatedEmergency = emergency.copyWith(
        status: EmergencyStatus.assigned,
        assignedResponderId: 'current_responder_id',
        assignedResponderName: 'Your Name',
        assignedAt: DateTime.now(),
      );
      await _firestoreService.updateEmergency(updatedEmergency);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Emergency accepted')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error accepting emergency: $e')),
      );
    }
  }

  Future<void> _rejectEmergency(EmergencyModel emergency) async {
    try {
      final updatedEmergency = emergency.copyWith(
        status: EmergencyStatus.pending,
        assignedResponderId: null,
        assignedResponderName: null,
      );
      await _firestoreService.updateEmergency(updatedEmergency);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Emergency rejected')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error rejecting emergency: $e')),
      );
    }
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: AppSpacing.sm),
          Text(
            value,
            style: AppTextStyles.headlineMedium(context).copyWith(
              color: color,
              fontSize: 24,
            ),
          ),
          Text(
            label,
            style: AppTextStyles.bodySmall(context).copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmergencyCard extends StatelessWidget {
  final EmergencyModel emergency;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  const _EmergencyCard({
    required this.emergency,
    required this.onAccept,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    final categoryColor = _getCategoryColor(emergency.category);

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: categoryColor,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                  ),
                  child: Text(
                    emergency.category.name.toUpperCase(),
                    style: AppTextStyles.bodySmall(context).copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  _formatTime(emergency.createdAt),
                  style: AppTextStyles.bodySmall(context).copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                const Icon(Icons.person, size: 20),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  emergency.civilianName ?? 'Unknown',
                  style: AppTextStyles.bodyMedium(context).copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            if (emergency.description != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                emergency.description!,
                style: AppTextStyles.bodyMedium(context),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                const Icon(Icons.location_on, size: 16),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    emergency.address ?? 'Location available',
                    style: AppTextStyles.bodySmall(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onAccept,
                    icon: const Icon(Icons.check),
                    label: const Text('Accept'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.success,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onReject,
                    icon: const Icon(Icons.close),
                    label: const Text('Reject'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.danger,
                      side: const BorderSide(color: AppColors.danger),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getCategoryColor(EmergencyCategory category) {
    switch (category) {
      case EmergencyCategory.medical:
        return AppColors.medical;
      case EmergencyCategory.fire:
        return AppColors.fire;
      case EmergencyCategory.crime:
        return AppColors.crime;
      case EmergencyCategory.accident:
        return AppColors.accident;
      case EmergencyCategory.disaster:
        return AppColors.disaster;
      case EmergencyCategory.threat:
        return AppColors.threat;
    }
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes} min ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hours ago';
    } else {
      return '${difference.inDays} days ago';
    }
  }
}
