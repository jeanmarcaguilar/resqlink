import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_sms/flutter_sms.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_text_styles.dart';

class OfflineModeScreen extends StatefulWidget {
  const OfflineModeScreen({super.key});

  @override
  State<OfflineModeScreen> createState() => _OfflineModeScreenState();
}

class _OfflineModeScreenState extends State<OfflineModeScreen> {
  final Connectivity _connectivity = Connectivity();
  bool _isOffline = false;
  List<String> _queuedMessages = [];

  @override
  void initState() {
    super.initState();
    _checkConnectivity();
    _connectivity.onConnectivityChanged.listen(_updateConnectionStatus);
  }

  Future<void> _checkConnectivity() async {
    final result = await _connectivity.checkConnectivity();
    _updateConnectionStatus(result);
  }

  void _updateConnectionStatus(List<ConnectivityResult> results) {
    setState(() {
      _isOffline = !results.contains(ConnectivityResult.wifi) &&
          !results.contains(ConnectivityResult.mobile);
    });
  }

  Future<void> _sendSMSEmergency() async {
    try {
      String message = 'SOS EMERGENCY! I need help at my location. '
          'Please contact emergency services immediately.';

      List<String> recipients = ['911', 'emergency_contact_number'];

      await sendSMS(message: message, recipients: recipients);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('SMS emergency sent')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error sending SMS: $e')),
      );
    }
  }

  void _queueMessage(String message) {
    setState(() {
      _queuedMessages.add(message);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Message queued for sync')),
    );
  }

  @override
  void dispose() {
    _connectivity.onConnectivityChanged.drain();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Offline Mode'),
        backgroundColor: AppColors.primary,
      ),
      body: _isOffline ? _buildOfflineUI() : _buildOnlineUI(),
    );
  }

  Widget _buildOfflineUI() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.warning.withOpacity(0.1),
            Colors.white,
          ],
        ),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.cloud_off,
                size: 80,
                color: AppColors.warning,
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                'You\'re Offline',
                style: AppTextStyles.headlineLarge(context),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Offline mode is active',
                style: AppTextStyles.bodyLarge(context).copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              _OfflineFeatureCard(
                icon: Icons.sms,
                title: 'SMS Emergency',
                description: 'Send SOS via SMS when internet is unavailable',
                color: AppColors.danger,
                onTap: _sendSMSEmergency,
              ),
              const SizedBox(height: AppSpacing.md),
              _OfflineFeatureCard(
                icon: Icons.map,
                title: 'Cached Maps',
                description: 'View downloaded maps for offline navigation',
                color: AppColors.primary,
                onTap: () {
                  // Show cached maps
                },
              ),
              const SizedBox(height: AppSpacing.md),
              _OfflineFeatureCard(
                icon: Icons.book,
                title: 'Offline Resources',
                description: 'Access first aid guides and emergency procedures',
                color: AppColors.success,
                onTap: () {
                  // Show offline resources
                },
              ),
              const SizedBox(height: AppSpacing.xl),
              if (_queuedMessages.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    border: Border.all(color: AppColors.warning),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Icon(Icons.cloud_queue, color: AppColors.warning),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            '${_queuedMessages.length} messages queued',
                            style: AppTextStyles.bodyMedium(context).copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Messages will sync when connection is restored',
                        style: AppTextStyles.bodySmall(context),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOnlineUI() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.cloud_done,
            size: 80,
            color: AppColors.success,
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            'You\'re Online',
            style: AppTextStyles.headlineLarge(context),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'All features are available',
            style: AppTextStyles.bodyLarge(context).copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _OfflineFeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final Color color;
  final VoidCallback onTap;

  const _OfflineFeatureCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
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
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              ),
              child: Icon(icon, color: color, size: 32),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.bodyLarge(context).copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: AppTextStyles.bodySmall(context).copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: AppColors.textHint,
            ),
          ],
        ),
      ),
    );
  }
}
