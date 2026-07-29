import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dairy_frontend/core/theme/app_dimensions.dart';
import 'package:dairy_frontend/core/theme/app_typography.dart';
import 'package:dairy_frontend/features/auth/providers/auth_provider.dart';
import 'package:dairy_frontend/shared/widgets/display/ai_assistant_avatar.dart';

class MiaChatScreen extends StatefulWidget {
  const MiaChatScreen({super.key});

  @override
  State<MiaChatScreen> createState() => _MiaChatScreenState();
}

class _MiaChatScreenState extends State<MiaChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<_ChatMessage> _messages = [];

  final List<_CustomAction> _actions = const [
    _CustomAction(icon: Icons.person_add_rounded, label: 'New Retailer'),
    _CustomAction(icon: Icons.inventory_2_rounded, label: 'Check Stock'),
    _CustomAction(icon: Icons.local_shipping_rounded, label: 'Plan Route'),
    _CustomAction(icon: Icons.payments_rounded, label: 'Log Payment'),
  ];

  final List<String> _suggestions = const [
    'Add a retailer',
    'Check my inventory',
    'Plan today\'s deliveries',
    'Record a collection',
    'How can you help me?',
  ];

  @override
  void initState() {
    super.initState();
    final userName = context.read<AuthProvider>().currentUser?.firstName;
    _messages.add(
      _ChatMessage(
        isUser: false,
        text: userName != null && userName.isNotEmpty
            ? 'Hi $userName, I\'m Mia. Just tell me what you need and I\'ll take care of it.'
            : 'Hi, I\'m Mia. Just tell me what you need and I\'ll take care of it.',
      ),
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    setState(() {
      _messages.add(_ChatMessage(isUser: true, text: trimmed));
    });
    _messageController.clear();
    _scrollToBottom();
    _simulateMiaReply(trimmed);
  }

  void _simulateMiaReply(String userMessage) {
    final reply = _buildReply(userMessage);
    Future.delayed(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      setState(() {
        _messages.add(_ChatMessage(isUser: false, text: reply));
      });
      _scrollToBottom();
    });
  }

  String _buildReply(String message) {
    final lower = message.toLowerCase();
    if (lower.contains('retailer')) {
      return 'On it. Tell me the retailer name and location and I\'ll add them to your network.';
    }
    if (lower.contains('inventory') || lower.contains('stock')) {
      return 'Let me look up your stock. What product are you checking on?';
    }
    if (lower.contains('deliver') || lower.contains('route') || lower.contains('plan')) {
      return 'I can help you plan routes and schedules. Which area or retailer should I include?';
    }
    if (lower.contains('collect') || lower.contains('payment') || lower.contains('due')) {
      return 'Ready to log a payment. Tell me the amount and retailer and I\'ll record it.';
    }
    if (lower.contains('help') || lower.contains('what can') || lower.contains('how')) {
      return 'Just tell me what you need done — add a retailer, check stock, plan deliveries, log payments. I\'ll handle the rest.';
    }
    return 'Got it. Tell me more and I\'ll take care of it.';
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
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
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1513),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: ListView(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                children: [
                  ..._messages.map((m) => _ChatBubble(message: m)),
                  const SizedBox(height: 16),
                  _buildCustomActions(),
                  const SizedBox(height: 12),
                  _buildSuggestions(),
                ],
              ),
            ),
            _buildInputBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: const BoxDecoration(
        color: Color(0xFF131A17),
      ),
      child: Row(
        children: [
          const AiAssistantAvatar(size: 44, mood: AiMood.smiling),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MIA Companion',
                  style: AppTypography.h3.copyWith(color: Colors.white),
                ),
                Text(
                  'Just tell me what you need',
                  style: AppTypography.caption.copyWith(
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: AppDimensions.radiusFull,
            ),
            child: Text(
              'Online',
              style: AppTypography.caption.copyWith(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Quick actions', style: AppTypography.h3.copyWith(color: Colors.white)),
        const SizedBox(height: 12),
        Row(
          children: _actions.map((a) {
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  left: a == _actions.first ? 0 : 6,
                  right: a == _actions.last ? 0 : 6,
                ),
                child: _ActionCard(action: a),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildSuggestions() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _suggestions
          .map(
            (s) => InkWell(
              onTap: () => _sendMessage(s),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A241F),
                  borderRadius: AppDimensions.radiusFull,
                  border: Border.all(color: const Color(0xFF6EDC9E).withValues(alpha: 0.3)),
                ),
                child: Text(
                  s,
                  style: AppTypography.bodySmall.copyWith(color: const Color(0xFF6EDC9E)),
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildInputBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      decoration: BoxDecoration(
        color: const Color(0xFF131A17),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFF1A241F),
                borderRadius: AppDimensions.radiusFull,
                border: Border.all(color: const Color(0xFF2A3A32)),
              ),
              child: TextField(
                controller: _messageController,
                onSubmitted: _sendMessage,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: 'Ask Mia anything...',
                  hintStyle: TextStyle(color: Color(0xFF5A6F62)),
                  border: InputBorder.none,
                ),
                maxLines: null,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            decoration: const BoxDecoration(
              color: Color(0xFF6EDC9E),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(Icons.send_rounded, color: Color(0xFF0F1513)),
              onPressed: () => _sendMessage(_messageController.text),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatMessage {
  final bool isUser;
  final String text;

  const _ChatMessage({required this.isUser, required this.text});
}

class _ChatBubble extends StatelessWidget {
  final _ChatMessage message;

  const _ChatBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment:
            message.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!message.isUser) ...[
            const AiAssistantAvatar(size: 32, mood: AiMood.smiling),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: message.isUser ? const Color(0xFF6EDC9E) : const Color(0xFF131A17),
                borderRadius: AppDimensions.radiusLg.copyWith(
                  bottomLeft: message.isUser
                      ? AppDimensions.radiusLg.bottomLeft
                      : const Radius.circular(4),
                  bottomRight: message.isUser
                      ? const Radius.circular(4)
                      : AppDimensions.radiusLg.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                message.text,
                style: AppTypography.bodySmall.copyWith(
                  color: message.isUser ? const Color(0xFF0F1513) : Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CustomAction {
  final IconData icon;
  final String label;

  const _CustomAction({required this.icon, required this.label});
}

class _ActionCard extends StatelessWidget {
  final _CustomAction action;

  const _ActionCard({required this.action});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${action.label} — coming soon'),
            backgroundColor: const Color(0xFF6EDC9E),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: const Color(0xFF131A17),
          borderRadius: AppDimensions.radiusLg,
          border: Border.all(color: const Color(0xFF1A241F)),
        ),
        child: Column(
          children: [
            Icon(action.icon, color: const Color(0xFF6EDC9E), size: 28),
            const SizedBox(height: 8),
            Text(
              action.label,
              style: AppTypography.caption.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
