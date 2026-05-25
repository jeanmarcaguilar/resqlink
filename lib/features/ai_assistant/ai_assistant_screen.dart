import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_text_styles.dart';

class AIAssistantScreen extends StatefulWidget {
  const AIAssistantScreen({super.key});

  @override
  State<AIAssistantScreen> createState() => _AIAssistantScreenState();
}

class _AIAssistantScreenState extends State<AIAssistantScreen> {
  final SpeechToText _speechToText = SpeechToText();
  final FlutterTts _flutterTts = FlutterTts();
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];

  bool _isListening = false;
  bool _isSpeaking = false;
  bool _isTyping = false;

  @override
  void initState() {
    super.initState();
    _initializeSpeech();
    _initializeTTS();
    _addMessage(
      ChatMessage(
        text: 'Hello! I\'m your AI Emergency Assistant. How can I help you today?',
        isUser: false,
      ),
    );
  }

  Future<void> _initializeSpeech() async {
    await _speechToText.initialize();
  }

  Future<void> _initializeTTS() async {
    await _flutterTts.setLanguage('en-US');
    await _flutterTts.setPitch(1.0);
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setSpeechRate(0.5);
  }

  Future<void> _startListening() async {
    if (!_isListening) {
      bool available = await _speechToText.initialize();
      if (available) {
        setState(() {
          _isListening = true;
        });

        _speechToText.listen(
          onResult: (result) {
            setState(() {
              _textController.text = result.recognizedWords;
            });
          },
        );
      }
    } else {
      setState(() {
        _isListening = false;
      });
      _speechToText.stop();
    }
  }

  Future<void> _sendMessage() async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    _addMessage(ChatMessage(text: text, isUser: true));
    _textController.clear();

    setState(() {
      _isTyping = true;
    });

    // Simulate AI response
    await Future.delayed(const Duration(seconds: 2));

    final response = _generateAIResponse(text);
    _addMessage(ChatMessage(text: response, isUser: false));

    setState(() {
      _isTyping = false;
    });

    // Speak the response
    await _speak(response);
  }

  String _generateAIResponse(String query) {
    final lowerQuery = query.toLowerCase();

    if (lowerQuery.contains('cpr') || lowerQuery.contains('cardiopulmonary')) {
      return '''For CPR:
1. Call 911 immediately
2. Place the person on their back on a firm surface
3. Kneel next to their neck and shoulders
4. Place the heel of one hand over the center of their chest
5. Put your other hand directly over the first hand
6. Push hard and fast - at least 2 inches deep, 100-120 compressions per minute
7. Continue until help arrives''';
    } else if (lowerQuery.contains('bleeding') || lowerQuery.contains('blood')) {
      return '''For severe bleeding:
1. Apply direct pressure with a clean cloth or bandage
2. If possible, elevate the injured area above the heart
3. If blood soaks through, add more cloth without removing the first
4. Apply a tourniquet if bleeding is life-threatening and won't stop
5. Keep the person calm and warm
6. Call emergency services immediately''';
    } else if (lowerQuery.contains('burn')) {
      return '''For burns:
1. Cool the burn with cool or lukewarm running water for 20 minutes
2. Remove any clothing or jewelry near the burn
3. Cover the burn with a sterile, non-stick bandage
4. Do not apply ice, butter, or ointments
5. Take over-the-counter pain relievers if needed
6. Seek medical attention for severe burns''';
    } else if (lowerQuery.contains('choking')) {
      return '''For choking:
1. Stand behind the person and wrap your arms around their waist
2. Make a fist with one hand and place it just above their navel
3. Grasp your fist with the other hand
4. Give quick, upward thrusts until the object is dislodged
5. If the person becomes unconscious, begin CPR''';
    } else if (lowerQuery.contains('heart attack') || lowerQuery.contains('chest pain')) {
      return '''For suspected heart attack:
1. Call 911 immediately
2. Have the person sit down and rest in a comfortable position
3. Loosen any tight clothing
4. If the person has been prescribed nitroglycerin, help them take it
5. If aspirin is available and not allergic, have them chew one
6. Monitor breathing and be prepared to perform CPR if needed''';
    } else {
      return '''I can help you with emergency first aid guidance. Ask me about:
- CPR and cardiac emergencies
- Bleeding control
- Burn treatment
- Choking relief
- Heart attack response
- And more emergency situations

What would you like to know?''';
    }
  }

  Future<void> _speak(String text) async {
    setState(() {
      _isSpeaking = true;
    });

    await _flutterTts.speak(text);

    setState(() {
      _isSpeaking = false;
    });
  }

  void _addMessage(ChatMessage message) {
    setState(() {
      _messages.add(message);
    });

    // Scroll to bottom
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

  @override
  void dispose() {
    _speechToText.stop();
    _flutterTts.stop();
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Emergency Assistant'),
        backgroundColor: AppColors.primary,
        actions: [
          IconButton(
            icon: Icon(_isSpeaking ? Icons.volume_up : Icons.volume_off),
            onPressed: () {
              // Toggle TTS
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: _messages.length + (_isTyping ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _messages.length && _isTyping) {
                  return const _TypingIndicator();
                }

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
                  icon: Icon(
                    _isListening ? Icons.mic : Icons.mic_none,
                    color: _isListening ? AppColors.danger : AppColors.primary,
                  ),
                  onPressed: _startListening,
                ),
                Expanded(
                  child: TextField(
                    controller: _textController,
                    decoration: InputDecoration(
                      hintText: 'Ask about emergency first aid...',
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
      ),
    );
  }
}

class ChatMessage {
  final String text;
  final bool isUser;

  ChatMessage({required this.text, required this.isUser});
}

class _MessageBubble extends StatelessWidget {
  final ChatMessage message;

  const _MessageBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        mainAxisAlignment:
            message.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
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
        ],
      ),
    );
  }
}

class _TypingIndicator extends StatelessWidget {
  const _TypingIndicator();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          SizedBox(width: AppSpacing.sm),
          Text('AI is thinking...'),
        ],
      ),
    );
  }
}
