import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/widgets/app_shell.dart';
import '../../../core/network/models.dart';
import '../controller/chat_controller.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ChatController());
    final textController = TextEditingController();

    return AppShell(
      currentIndex: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Chat'),
          actions: [
            // Document filter selector
            Obx(() {
              if (controller.documents.isEmpty) return const SizedBox.shrink();
              return _DocumentSelector(
                documents: controller.documents,
                selectedId: controller.selectedDocId.value,
                onChanged: controller.selectDocument,
              );
            }),
          ],
        ),
        body: Column(
          children: [
            // Messages list
            Expanded(
              child: Obx(() {
                if (controller.messages.isEmpty) {
                  return _buildEmptyState(context);
                }
                return _MessageList(
                  messages: controller.messages,
                  isLoading: controller.isLoading.value,
                );
              }),
            ),

            // Input bar
            _ChatInputBar(
              textController: textController,
              onSend: (text) {
                controller.sendMessage(text);
                textController.clear();
              },
              isLoading: controller.isLoading,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.forum_outlined, size: 64, color: colors.primary.withValues(alpha: 0.4)),
          const SizedBox(height: 16),
          Text(
            'Ask anything about your documents',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Get answers backed by your uploaded files',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant.withValues(alpha: 0.7),
                ),
          ),
        ],
      ),
    );
  }
}

/// Dropdown to filter chat to a specific document.
class _DocumentSelector extends StatelessWidget {
  final List<Document> documents;
  final String? selectedId;
  final ValueChanged<String?> onChanged;

  const _DocumentSelector({
    required this.documents,
    required this.selectedId,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String?>(
      icon: const Icon(Icons.filter_list),
      tooltip: 'Filter by document',
      onSelected: onChanged,
      itemBuilder: (_) => [
        // "All documents" option
        PopupMenuItem<String?>(
          value: null,
          child: Row(
            children: [
              Icon(
                selectedId == null ? Icons.radio_button_checked : Icons.radio_button_off,
                size: 18,
              ),
              const SizedBox(width: 8),
              const Text('All documents'),
            ],
          ),
        ),
        const PopupMenuDivider(),
        // Each document
        ...documents.map(
          (doc) => PopupMenuItem<String?>(
            value: doc.id,
            child: Row(
              children: [
                Icon(
                  selectedId == doc.id ? Icons.radio_button_checked : Icons.radio_button_off,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    doc.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Scrollable list of chat messages with a typing indicator.
class _MessageList extends StatelessWidget {
  final List<ChatMessage> messages;
  final bool isLoading;

  const _MessageList({
    required this.messages,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    // Total items: messages + optional loading indicator
    final itemCount = messages.length + (isLoading ? 1 : 0);

    return ListView.builder(
      reverse: true,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: itemCount,
      itemBuilder: (context, index) {
        // Reversed list — index 0 is the bottom (most recent)
        if (isLoading && index == 0) {
          return const _TypingIndicator();
        }
        final msgIndex = messages.length - 1 - (isLoading ? index - 1 : index);
        return _ChatBubble(message: messages[msgIndex]);
      },
    );
  }
}

/// Single chat bubble — user (right, primary) or assistant (left, card).
class _ChatBubble extends StatelessWidget {
  final ChatMessage message;

  const _ChatBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Align(
      alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        margin: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment:
              message.isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            // Message bubble
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: message.isUser
                    ? colors.primary
                    : colors.surfaceContainerHighest,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(message.isUser ? 16 : 4),
                  bottomRight: Radius.circular(message.isUser ? 4 : 16),
                ),
              ),
              child: Text(
                message.content,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: message.isUser
                          ? colors.onPrimary
                          : colors.onSurface,
                    ),
              ),
            ),

            // Source citations (assistant only)
            if (message.hasSources) _SourcesList(sources: message.sources),
          ],
        ),
      ),
    );
  }
}

/// Expandable source citations shown below assistant messages.
class _SourcesList extends StatelessWidget {
  final List<SearchResult> sources;

  const _SourcesList({required this.sources});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(bottom: 4),
        dense: true,
        title: Text(
          '${sources.length} source${sources.length == 1 ? '' : 's'}',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: colors.primary,
              ),
        ),
        leading: Icon(Icons.source, size: 16, color: colors.primary),
        children: sources.map((source) {
          final title = source.document?.title ?? 'Document';
          return ListTile(
            dense: true,
            visualDensity: VisualDensity.compact,
            leading: const Icon(Icons.description_outlined, size: 18),
            title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text(
              source.content,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            onTap: () => Get.toNamed('/documents/${source.documentId}'),
          );
        }).toList(),
      ),
    );
  }
}

/// Animated dots shown while waiting for the AI response.
class _TypingIndicator extends StatelessWidget {
  const _TypingIndicator();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: colors.surfaceContainerHighest,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
            bottomRight: Radius.circular(16),
            bottomLeft: Radius.circular(4),
          ),
        ),
        child: SizedBox(
          width: 48,
          height: 20,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(3, (i) {
              return _BouncingDot(delay: i * 150, color: colors.onSurfaceVariant);
            }),
          ),
        ),
      ),
    );
  }
}

/// Single bouncing dot for the typing animation.
class _BouncingDot extends StatefulWidget {
  final int delay;
  final Color color;

  const _BouncingDot({required this.delay, required this.color});

  @override
  State<_BouncingDot> createState() => _BouncingDotState();
}

class _BouncingDotState extends State<_BouncingDot> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _animation = Tween<double>(begin: 0, end: -6).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    // Start the animation after the delay
    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _controller.repeat(reverse: true);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _animation.value),
          child: child,
        );
      },
      child: Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          color: widget.color.withValues(alpha: 0.5),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

/// Bottom input bar with text field and send button.
class _ChatInputBar extends StatelessWidget {
  final TextEditingController textController;
  final ValueChanged<String> onSend;
  final RxBool isLoading;

  const _ChatInputBar({
    required this.textController,
    required this.onSend,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 8,
        top: 8,
        bottom: MediaQuery.of(context).padding.bottom + 8,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        border: Border(
          top: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.5)),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: textController,
              textInputAction: TextInputAction.send,
              decoration: const InputDecoration(
                hintText: 'Ask about your documents...',
                border: OutlineInputBorder(),
              ),
              onSubmitted: (text) {
                if (text.trim().isNotEmpty) onSend(text);
              },
            ),
          ),
          const SizedBox(width: 8),
          Obx(() => IconButton.filled(
                onPressed: isLoading.value
                    ? null
                    : () {
                        if (textController.text.trim().isNotEmpty) {
                          onSend(textController.text);
                        }
                      },
                icon: isLoading.value
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colors.onPrimary,
                        ),
                      )
                    : const Icon(Icons.send),
              )),
        ],
      ),
    );
  }
}
