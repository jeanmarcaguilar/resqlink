import 'package:flutter/material.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_text_styles.dart';

class ChatScreen extends StatefulWidget {
  final String? channelId;
  final String? targetUserId;

  const ChatScreen({
    super.key,
    this.channelId,
    this.targetUserId,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];

  bool _isVideoCall = false;
  bool _isMuted = false;
  bool _isSpeakerOn = false;
  bool _isCameraOff = false;

  // Agora RTC Engine
  late RtcEngine _engine;

  @override
  void initState() {
    super.initState();
    _initializeAgora();
    _addInitialMessages();
  }

  Future<void> _initializeAgora() async {
    // Initialize Agora RTC Engine
    _engine = createAgoraRtcEngine();
    await _engine.initialize(const RtcEngineContext(
      appId: 'YOUR_AGORA_APP_ID',
    ));

    // Set event handlers
    _engine.setEventHandler(RtcEngineEventHandler(
      onJoinChannelSuccess: (RtcConnection connection, int elapsed) {
        print('Joined channel: ${connection.channelId}');
      },
      onUserJoined: (RtcConnection connection, int remoteUid, int elapsed) {
        print('Remote user joined: $remoteUid');
      },
      onUserOffline: (RtcConnection connection, int remoteUid,
          UserOfflineReasonType reason) {
        print('Remote user offline: $remoteUid');
      },
    ));
  }

  void _addInitialMessages() {
    _messages.addAll([
      ChatMessage(
        text: 'Hello! How can I help you?',
        isUser: false,
        timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
      ),
      ChatMessage(
        text: 'I need assistance with my emergency situation.',
        isUser: true,
        timestamp: DateTime.now().subtract(const Duration(minutes: 4)),
      ),
    ]);
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add(ChatMessage(
        text: text,
        isUser: true,
        timestamp: DateTime.now(),
      ));
      _messageController.clear();
    });

    // Scroll to bottom
    _scrollToBottom();

    // Simulate response
    await Future.delayed(const Duration(seconds: 1));
    setState(() {
      _messages.add(ChatMessage(
        text: 'I understand. Help is on the way.',
        isUser: false,
        timestamp: DateTime.now(),
      ));
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _startVideoCall() async {
    try {
      await _engine.joinChannel(
        token: 'YOUR_TOKEN',
        channelId: widget.channelId ?? 'default_channel',
        uid: 0,
        options: const ChannelMediaOptions(
          channelProfile: ChannelProfileType.communication,
        ),
      );

      setState(() {
        _isVideoCall = true;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error starting video call: $e')),
      );
    }
  }

  Future<void> _endCall() async {
    await _engine.leaveChannel();
    setState(() {
      _isVideoCall = false;
    });
  }

  Future<void> _toggleMute() async {
    await _engine.muteLocalAudioStream(_isMuted);
    setState(() {
      _isMuted = !_isMuted;
    });
  }

  Future<void> _toggleSpeaker() async {
    await _engine.setEnableSpeakerphone(!_isSpeakerOn);
    setState(() {
      _isSpeakerOn = !_isSpeakerOn;
    });
  }

  Future<void> _toggleCamera() async {
    await _engine.muteLocalVideoStream(_isCameraOff);
    setState(() {
      _isCameraOff = !_isCameraOff;
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _engine.release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency Chat'),
        backgroundColor: AppColors.primary,
        actions: [
          IconButton(
            icon: const Icon(Icons.videocam),
            onPressed: _isVideoCall ? null : _startVideoCall,
          ),
          IconButton(
            icon: const Icon(Icons.call),
            onPressed: () {
              // Start voice call
            },
          ),
        ],
      ),
      body: _isVideoCall ? _buildVideoCallUI() : _buildChatUI(),
    );
  }

  Widget _buildChatUI() {
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: _messages.length,
            itemBuilder: (context, index) {
              final message = _messages[index];
              return _MessageBubble(message: message);
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
              ),
            ],
          ),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.attach_file),
                onPressed: () {
                  // Attach file
                },
              ),
              Expanded(
                child: TextField(
                  controller: _messageController,
                  decoration: InputDecoration(
                    hintText: 'Type a message...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                  ),
                  onSubmitted: (_) => _sendMessage(),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              IconButton(
                icon: const Icon(Icons.send),
                color: AppColors.primary,
                onPressed: _sendMessage,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildVideoCallUI() {
    return Stack(
      children: [
        // Remote video view (placeholder)
        Container(
          color: Colors.black,
          child: const Center(
            child: Text(
              'Remote Video',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ),
        // Local video view (placeholder)
        Positioned(
          top: 16,
          right: 16,
          child: Container(
            width: 120,
            height: 160,
            decoration: BoxDecoration(
              color: Colors.grey[800],
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: const Center(
              child: Text(
                'You',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ),
        ),
        // Call controls
        Positioned(
          bottom: 32,
          left: 0,
          right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _CallControlButton(
                icon: _isMuted ? Icons.mic_off : Icons.mic,
                label: _isMuted ? 'Unmute' : 'Mute',
                onPressed: _toggleMute,
                isActive: _isMuted,
              ),
              const SizedBox(width: AppSpacing.md),
              _CallControlButton(
                icon: _isSpeakerOn ? Icons.volume_up : Icons.volume_down,
                label: _isSpeakerOn ? 'Speaker' : 'Earpiece',
                onPressed: _toggleSpeaker,
                isActive: _isSpeakerOn,
              ),
              const SizedBox(width: AppSpacing.md),
              _CallControlButton(
                icon: _isCameraOff ? Icons.videocam_off : Icons.videocam,
                label: _isCameraOff ? 'Camera Off' : 'Camera On',
                onPressed: _toggleCamera,
                isActive: _isCameraOff,
              ),
              const SizedBox(width: AppSpacing.md),
              _CallControlButton(
                icon: Icons.call_end,
                label: 'End',
                onPressed: _endCall,
                isActive: true,
                color: AppColors.danger,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
  });
}

class _MessageBubble extends StatelessWidget {
  final ChatMessage message;

  const _MessageBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: message.isUser
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.75,
            ),
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: message.isUser ? AppColors.primary : Colors.grey[200],
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
            child: Text(
              message.text,
              style: AppTextStyles.bodyMedium(context).copyWith(
                color: message.isUser ? Colors.white : Colors.black87,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _formatTime(message.timestamp),
            style: AppTextStyles.bodySmall(context).copyWith(
              color: AppColors.textHint,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} min ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hours ago';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
  }
}

class _CallControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool isActive;
  final Color? color;

  const _CallControlButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    required this.isActive,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: color ?? (isActive ? Colors.white : Colors.white.withOpacity(0.3)),
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: Icon(icon, color: color != null ? Colors.white : Colors.black),
            onPressed: onPressed,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppTextStyles.bodySmall(context).copyWith(
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}
