import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dairy_frontend/core/constants/app_constants.dart';
import 'package:dairy_frontend/core/theme/app_colors.dart';
import 'package:dairy_frontend/core/theme/app_dimensions.dart';
import 'package:dairy_frontend/core/theme/app_typography.dart';
import 'package:dairy_frontend/features/auth/providers/auth_provider.dart';
import 'package:dairy_frontend/features/chat/models/chat_message.dart';
import 'package:dairy_frontend/features/chat/models/products_flow.dart';
import 'package:dairy_frontend/features/chat/models/staff_flow.dart';
import 'package:dairy_frontend/features/products/providers/product_provider.dart';
import 'package:dairy_frontend/features/staff_management/providers/staff_provider.dart';
import 'package:dairy_frontend/shared/widgets/display/ai_assistant_avatar.dart';

class MiaChatScreen extends StatefulWidget {
  const MiaChatScreen({super.key});

  @override
  State<MiaChatScreen> createState() => _MiaChatScreenState();
}

class _MiaChatScreenState extends State<MiaChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];

  final StaffConversationFlow _staffFlow = StaffConversationFlow();
  final ProductsConversationFlow _productsFlow = ProductsConversationFlow();
  String? _activeFlowId;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showWelcome();
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _showWelcome() {
    final userName = context.read<AuthProvider>().currentUser?.firstName;
    setState(() {
      _messages.add(ChatMessage.text(
        userName != null && userName.isNotEmpty
            ? 'Hi $userName! I\'m ${AppConstants.aiAssistantName}, your AI assistant for ${AppConstants.appName}.'
            : 'Hi! I\'m ${AppConstants.aiAssistantName}, your AI assistant for ${AppConstants.appName}.',
      ));
      _messages.add(ChatMessage.text(
        'Everything runs through me. Tap a feature below to get started — I\'ll guide you through each step.',
      ));
      _messages.add(_buildFeatureChoices());
    });
    _scrollToBottom();
  }

  ChatMessage _buildFeatureChoices() {
    return ChatMessage.actionChoices(
      text: 'What would you like to do?',
      choices: [
        const ActionChoice(
          id: 'staff',
          label: 'Staff Management',
          subtitle: 'Invite team members, manage roles & permissions',
          icon: Icons.people_rounded,
          color: Color(0xFF2563EB),
        ),
        const ActionChoice(
          id: 'products',
          label: 'Products',
          subtitle: 'Manage product families, SKUs & pricing',
          icon: Icons.inventory_2_rounded,
          color: Color(0xFF0D9488),
        ),
        const ActionChoice(
          id: 'retailers',
          label: 'Retailers',
          subtitle: 'Add and manage retailer network',
          icon: Icons.storefront_rounded,
          color: Color(0xFF7C3AED),
        ),
        const ActionChoice(
          id: 'delivery',
          label: 'Planning & Delivery',
          subtitle: 'Plan routes and schedule deliveries',
          icon: Icons.local_shipping_rounded,
          color: Color(0xFFDB2777),
        ),
      ],
    );
  }

  void _onActionTapped(String actionId) {
    if (_isProcessing) return;

    if (actionId == 'staff') {
      _activeFlowId = 'staff';
      final orgId = context.read<AuthProvider>().organizationId;
      _staffFlow.reset(organizationId: orgId);
      final msg = _staffFlow.getInitialMessage();
      _addMessage(msg);
      _scrollToBottom();
      return;
    }

    if (actionId == 'products') {
      _activeFlowId = 'products';
      _productsFlow.reset();
      final msg = _productsFlow.getInitialMessage();
      _addMessage(msg);
      _scrollToBottom();
      return;
    }

    if (actionId == 'retailers' || actionId == 'delivery') {
      _addMessage(ChatMessage.text(
        '$actionId is launching soon! I\'ll let you know when it\'s ready.',
      ));
      _scrollToBottom();
      return;
    }

    if (_activeFlowId == 'staff') {
      _handleStaffAction(actionId);
    } else if (_activeFlowId == 'products') {
      _handleProductsAction(actionId);
    }
  }

  void _handleStaffAction(String actionId) {
    final msg = _staffFlow.handleActionTap(actionId);
    if (msg != null) {
      _addMessage(msg);
    }
    if (_staffFlow.currentStep == StaffFlowStep.inviteRole) {
      _executeStaffAction();
    } else if (_staffFlow.currentStep == StaffFlowStep.viewList ||
        _staffFlow.currentStep == StaffFlowStep.manageRoles) {
      _executeStaffAction();
    } else if (_staffFlow.currentStep == StaffFlowStep.done) {
      _executeStaffAction();
    }
    _scrollToBottom();
  }

  Future<void> _executeStaffAction() async {
    final provider = context.read<StaffProvider>();
    setState(() => _isProcessing = true);
    try {
      final msg = await _staffFlow.executeAction(provider);
      if (msg != null && mounted) {
        _replaceLastMessage(msg);
        _scrollToBottom();
      }
    } catch (e) {
      if (mounted) {
        _replaceLastMessage(ChatMessage.text('Something went wrong: $e'));
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  void _sendMessage(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _isProcessing) return;

    setState(() {
      _messages.add(ChatMessage.text(trimmed, isUser: true));
    });
    _messageController.clear();
    _scrollToBottom();

    if (_activeFlowId == 'staff') {
      _handleStaffTextInput(trimmed);
    } else if (_activeFlowId == 'products') {
      _handleProductsTextInput(trimmed);
    } else {
      _handleGenericInput(trimmed);
    }
  }

  void _handleStaffTextInput(String text) {
    final msg = _staffFlow.handleTextInput(text);
    if (msg != null) {
      _addMessage(msg);
      _scrollToBottom();
    }

    final step = _staffFlow.currentStep;
    if (step == StaffFlowStep.inviteRole) {
      _executeStaffAction();
    } else if (step == StaffFlowStep.done) {
      _executeStaffAction();
    }
  }

  void _handleProductsAction(String actionId) {
    final msg = _productsFlow.handleActionTap(actionId);
    if (msg != null) {
      _addMessage(msg);
    }
    final step = _productsFlow.currentStep;
    if (step == ProductsFlowStep.createFamilyCategory ||
        step == ProductsFlowStep.createSKUFamily ||
        step == ProductsFlowStep.createSKUUnit ||
        step == ProductsFlowStep.createSKUPackage) {
      _executeProductsAction();
    } else if (step == ProductsFlowStep.done) {
      _executeProductsAction();
    }
    _scrollToBottom();
  }

  Future<void> _executeProductsAction() async {
    final provider = context.read<ProductProvider>();
    setState(() => _isProcessing = true);
    try {
      final msg = await _productsFlow.executeAction(provider);
      if (msg != null && mounted) {
        _replaceLastMessage(msg);
        _scrollToBottom();
      }
    } catch (e) {
      if (mounted) {
        _replaceLastMessage(ChatMessage.text('Something went wrong: $e'));
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  void _handleProductsTextInput(String text) {
    final msg = _productsFlow.handleTextInput(text);
    if (msg != null) {
      _addMessage(msg);
      _scrollToBottom();
    }

    final step = _productsFlow.currentStep;
    if (step == ProductsFlowStep.createFamilyCategory) {
      _executeProductsAction();
    } else if (step == ProductsFlowStep.createSKUUnit) {
      _executeProductsAction();
    } else if (step == ProductsFlowStep.done) {
      _executeProductsAction();
    }
  }

  void _handleGenericInput(String text) {
    final lower = text.toLowerCase();
    if (lower.contains('staff') || lower.contains('team') || lower.contains('invite') ||
        lower.contains('employee') || lower.contains('hire')) {
      _onActionTapped('staff');
      return;
    }
    if (lower.contains('product') || lower.contains('sku') || lower.contains('pricing') ||
        lower.contains('family')) {
      _onActionTapped('products');
      return;
    }
    _addMessage(ChatMessage.text(
      'I can help with Staff Management, Products, Retailers, and more. Tap a feature above to get started!',
    ));
    _scrollToBottom();
  }

  void _addMessage(ChatMessage msg) {
    setState(() => _messages.add(msg));
  }

  void _replaceLastMessage(ChatMessage msg) {
    setState(() {
      if (_messages.isNotEmpty) {
        _messages.removeLast();
      }
      _messages.add(msg);
    });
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
      backgroundColor: AppColors.surfaceDim,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  return _buildMessageWidget(_messages[index]);
                },
              ),
            ),
            _buildInputBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageWidget(ChatMessage message) {
    switch (message.type) {
      case MessageType.text:
        return _ChatBubble(message: message);
      case MessageType.actionChoices:
        return _ActionChoicesWidget(
          message: message,
          onTap: _onActionTapped,
        );
      case MessageType.formField:
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ChatBubble(message: ChatMessage.text(message.formField!.prompt)),
              if (message.formField!.options != null) ...[
                const SizedBox(height: 8),
                _OptionChips(
                  options: message.formField!.options!,
                  onSelected: (value) => _sendMessage(value),
                ),
              ],
              if (message.formField!.hintText != null)
                Padding(
                  padding: const EdgeInsets.only(left: 40, top: 4),
                  child: Text(
                    message.formField!.isOptional
                        ? '${message.formField!.hintText} (optional)'
                        : message.formField!.hintText!,
                    style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                  ),
                ),
            ],
          ),
        );
      case MessageType.loading:
        return _LoadingBubble(text: message.text ?? '');
      case MessageType.result:
        return _ResultCard(result: message.result!);
    }
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF7C3AED), Color(0xFF2563EB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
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
                  AppConstants.aiAssistantName,
                  style: AppTypography.h3.copyWith(color: Colors.white),
                ),
                Text(
                  'Your AI assistant · ${AppConstants.appName}',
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

  Widget _buildInputBar() {
    final formField = _messages.isNotEmpty
        ? _messages.lastWhere(
            (m) => m.type == MessageType.formField,
            orElse: () => ChatMessage.text(''),
          )
        : null;
    final hint = formField?.formField?.hintText ?? 'Ask ${AppConstants.aiAssistantName} anything…';

    final activeFlow = _activeFlowId;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          if (activeFlow != null)
            GestureDetector(
              onTap: () {
                setState(() {
                  _activeFlowId = null;
                  _staffFlow.reset();
                  _productsFlow.reset();
                  _messages.add(_buildFeatureChoices());
                });
                _scrollToBottom();
              },
              child: Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: AppColors.surfaceDim,
                  borderRadius: AppDimensions.radiusMd,
                ),
                child: const Icon(
                  Icons.arrow_back_rounded,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.surfaceDim,
                borderRadius: AppDimensions.radiusFull,
                border: Border.all(color: AppColors.border),
              ),
              child: TextField(
                controller: _messageController,
                onSubmitted: _sendMessage,
                decoration: InputDecoration(
                  hintText: hint,
                  border: InputBorder.none,
                ),
                maxLines: null,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF7C3AED), Color(0xFF2563EB)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: Icon(
                _isProcessing ? Icons.hourglass_top_rounded : Icons.send_rounded,
                color: Colors.white,
              ),
              onPressed: _isProcessing
                  ? null
                  : () => _sendMessage(_messageController.text),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final ChatMessage message;

  const _ChatBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: message.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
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
                color: message.isUser ? AppColors.primary : AppColors.surface,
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
                message.text ?? '',
                style: AppTypography.bodySmall.copyWith(
                  color: message.isUser ? Colors.white : AppColors.text,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionChoicesWidget extends StatelessWidget {
  final ChatMessage message;
  final void Function(String actionId) onTap;

  const _ActionChoicesWidget({
    required this.message,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (message.text != null && message.text!.isNotEmpty) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AiAssistantAvatar(size: 32, mood: AiMood.smiling),
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: AppDimensions.radiusLg.copyWith(
                        bottomLeft: const Radius.circular(4),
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
                      message.text!,
                      style: AppTypography.bodySmall.copyWith(color: AppColors.text),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
          ...message.actionChoices!.map((choice) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _ActionCard(choice: choice, onTap: () => onTap(choice.id)),
          )),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final ActionChoice choice;
  final VoidCallback onTap;

  const _ActionCard({required this.choice, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppDimensions.radiusLg,
      child: Container(
        padding: AppDimensions.cardPadding,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppDimensions.radiusLg,
          border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: choice.color.withValues(alpha: 0.12),
                borderRadius: AppDimensions.radiusMd,
              ),
              child: Icon(choice.icon, color: choice.color, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(choice.label, style: AppTypography.h4),
                  const SizedBox(height: 2),
                  Text(
                    choice.subtitle,
                    style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary, size: 20),
          ],
        ),
      ),
    );
  }
}

class _OptionChips extends StatelessWidget {
  final List<String> options;
  final void Function(String) onSelected;

  const _OptionChips({required this.options, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 40, bottom: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: options
            .map((opt) => ActionChip(
                  label: Text(opt),
                  onPressed: () => onSelected(opt),
                  backgroundColor: AppColors.primaryLight,
                  side: BorderSide(color: AppColors.primary.withValues(alpha: 0.25)),
                  labelStyle: AppTypography.bodySmall.copyWith(color: AppColors.primary),
                ))
            .toList(),
      ),
    );
  }
}

class _LoadingBubble extends StatefulWidget {
  final String text;

  const _LoadingBubble({required this.text});

  @override
  State<_LoadingBubble> createState() => _LoadingBubbleState();
}

class _LoadingBubbleState extends State<_LoadingBubble>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AiAssistantAvatar(size: 32, mood: AiMood.thinking),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppDimensions.radiusLg.copyWith(
                  bottomLeft: const Radius.circular(4),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) {
                      return SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor: AlwaysStoppedAnimation(
                            AppColors.primary.withValues(alpha: 0.3 + _controller.value * 0.7),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      widget.text,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final ResultData result;

  const _ResultCard({required this.result});

  @override
  Widget build(BuildContext context) {
    final color = result.isSuccess ? const Color(0xFF0D9488) : const Color(0xFFDC2626);
    final bgColor = result.isSuccess
        ? const Color(0xFF0D9488).withValues(alpha: 0.08)
        : const Color(0xFFDC2626).withValues(alpha: 0.08);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AiAssistantAvatar(size: 32, mood: AiMood.smiling),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: AppDimensions.radiusLg.copyWith(
                  bottomLeft: const Radius.circular(4),
                ),
                border: Border.all(color: color.withValues(alpha: 0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        result.isSuccess
                            ? Icons.check_circle_rounded
                            : Icons.error_rounded,
                        color: color,
                        size: 22,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          result.title,
                          style: AppTypography.h4.copyWith(color: color),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    result.message,
                    style: AppTypography.bodySmall.copyWith(color: AppColors.text),
                  ),
                  if (result.details != null && result.details!.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    ...result.details!.map((d) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('  ·  ', style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary)),
                          Expanded(
                            child: Text(
                              d,
                              style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
                            ),
                          ),
                        ],
                      ),
                    )),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
