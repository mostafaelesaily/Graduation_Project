import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/scheduler.dart';
import 'package:go_router/go_router.dart';

import 'package:medlink/Features/AiChatBot/Presentation/Cubit/chatbot_cubit.dart';
import 'package:medlink/Features/AiChatBot/Presentation/Cubit/chatbot_state.dart';
import 'package:medlink/Features/AiChatBot/Presentation/Widgets/speech_recognition.dart';

class ChatBotBottomSheet extends StatefulWidget {
  const ChatBotBottomSheet({super.key});

  @override
  State<ChatBotBottomSheet> createState() => _ChatBotBottomSheetState();
}

class _ChatBotBottomSheetState extends State<ChatBotBottomSheet> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  bool _isListening = false;

  @override
  void initState() {
    super.initState();

    // Rebuild the input row whenever the text changes.
    _controller.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _onListeningChanged(bool listening) {
    if (!mounted) return;

    setState(() {
      _isListening = listening;
    });
  }

  void _sendMessage() {
    final text = _controller.text.trim();

    if (text.isEmpty) return;

    _controller.clear();

    context.read<ChatbotCubit>().sendMessage(text);
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;

      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  void _handleSuggestedAction(ChatMessage message) {
    final action = message.suggestedAction;

    if (action == null || action.screen == null) return;

    final screen = action.screen!;

    switch (screen) {
      case 'patient.search':
      case 'patient.ai_search':
        final specialty = message.specialty;

        Navigator.pop(context);

        if (specialty != null && specialty.isNotEmpty) {
          context.push('/search?q=${Uri.encodeComponent(specialty)}');
        } else {
          context.push('/search');
        }
        break;

      case 'patient.appointments':
      case 'patient.home':
        Navigator.pop(context);
        context.go('/home');
        break;

      case 'patient.profile':
        Navigator.pop(context);
        context.push('/patient/profile');
        break;

      default:
        debugPrint('Unknown chatbot action: $screen');
    }
  }

  Future<void> _resetConversation() async {
    await context.read<ChatbotCubit>().resetConversation();
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedPadding(
      duration: const Duration(milliseconds: 200),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.8,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          children: [
            // Drag handle
            const SizedBox(height: 12),

            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(10),
              ),
            ),

            // Header
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.blue.shade50,
                    child: Image.asset(
                      'assets/images/chatbot_icon.png',
                      width: 42,
                      height: 42,
                    ),
                  ),

                  const SizedBox(width: 12),

                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'MedLink AI',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Your healthcare assistant',
                          style: TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                      ],
                    ),
                  ),

                  // Reset conversation
                  BlocBuilder<ChatbotCubit, ChatbotState>(
                    builder: (context, state) {
                      return IconButton(
                        tooltip: 'New conversation',
                        onPressed: state.isLoading ? null : _resetConversation,
                        icon: const Icon(Icons.refresh),
                      );
                    },
                  ),

                  // Close chatbot
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),

            const Divider(height: 1),

            // Messages
            Expanded(
              child: BlocConsumer<ChatbotCubit, ChatbotState>(
                listener: (context, state) {
                  _scrollToBottom();

                  if (state.errorMessage != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(state.errorMessage!),
                        backgroundColor: Colors.red.shade700,
                      ),
                    );
                  }
                },
                builder: (context, state) {
                  return ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount:
                        state.messages.length + (state.isLoading ? 1 : 0),
                    itemBuilder: (context, index) {
                      // Typing indicator
                      if (index == state.messages.length) {
                        return const _TypingIndicator();
                      }

                      final message = state.messages[index];

                      return _MessageBubble(
                        message: message,
                        onSuggestedAction: () {
                          _handleSuggestedAction(message);
                        },
                      );
                    },
                  );
                },
              ),
            ),

            // Input field and action button
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
              child: Row(
                children: [
                  // Text input
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      textCapitalization: TextCapitalization.sentences,
                      minLines: 1,
                      maxLines: 4,
                      decoration: InputDecoration(
                        hintText: _isListening
                            ? 'Listening...'
                            : 'Ask anything...',
                        filled: true,
                        fillColor: const Color(0xFFF1F5F9),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(28),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 14,
                        ),
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),

                  const SizedBox(width: 10),

                  // Microphone / Send button
                  BlocBuilder<ChatbotCubit, ChatbotState>(
                    builder: (context, state) {
                      final hasText = _controller.text.trim().isNotEmpty;

                      return CircleAvatar(
                        backgroundColor: state.isLoading
                            ? Colors.grey
                            : const Color(0xFF1877D2),
                        child: hasText
                            ? IconButton(
                                tooltip: 'Send message',
                                onPressed: state.isLoading
                                    ? null
                                    : _sendMessage,
                                icon: const Icon(
                                  Icons.send_rounded,
                                  color: Colors.white,
                                  size: 19,
                                ),
                              )
                            : SpeechRecognition(
                                controller: _controller,
                                onListeningChanged: _onListeningChanged,
                              ),
                      );
                    },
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

// ==================================================
// MESSAGE BUBBLE
// ==================================================

class _MessageBubble extends StatelessWidget {
  final ChatMessage message;
  final VoidCallback onSuggestedAction;

  const _MessageBubble({
    required this.message,
    required this.onSuggestedAction,
  });

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isUser ? const Color(0xFF1877D2) : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Message text
            Text(
              message.text,
              textDirection: message.language == 'ar'
                  ? TextDirection.rtl
                  : TextDirection.ltr,
              style: TextStyle(
                color: isUser ? Colors.white : Colors.black87,
                fontSize: 14,
              ),
            ),

            // Disclaimer
            if (message.disclaimer != null &&
                message.disclaimer!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                message.disclaimer!,
                style: TextStyle(
                  color: isUser ? Colors.white70 : Colors.black54,
                  fontSize: 11,
                ),
              ),
            ],

            // Urgency badge
            if (message.urgency != null && message.urgency!.isNotEmpty) ...[
              const SizedBox(height: 10),
              _UrgencyBadge(urgency: message.urgency!),
            ],

            // Suggested action
            if (!isUser && message.suggestedAction != null) ...[
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: onSuggestedAction,
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF1877D2),
                  side: const BorderSide(color: Color(0xFF1877D2)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  message.suggestedAction!.label ?? 'View suggested action',
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ==================================================
// URGENCY BADGE
// ==================================================

class _UrgencyBadge extends StatelessWidget {
  final String urgency;

  const _UrgencyBadge({required this.urgency});

  @override
  Widget build(BuildContext context) {
    final normalizedUrgency = urgency.toLowerCase();

    final Color color;

    if (normalizedUrgency == 'emergency') {
      color = Colors.red;
    } else if (normalizedUrgency == 'urgent') {
      color = Colors.orange;
    } else {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        urgency.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

// ==================================================
// TYPING INDICATOR
// ==================================================

class _TypingIndicator extends StatelessWidget {
  const _TypingIndicator();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 10),
            Text(
              'MedLink AI is typing...',
              style: TextStyle(color: Colors.black54, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
