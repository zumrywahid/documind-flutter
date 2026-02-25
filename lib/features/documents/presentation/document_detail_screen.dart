import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/widgets/status_badge.dart';
import '../controller/document_detail_controller.dart';

/// Shows full details for a single document with process/delete actions.
class DocumentDetailScreen extends StatelessWidget {
  const DocumentDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(DocumentDetailController());

    return Scaffold(
      appBar: AppBar(
        title: Obx(() {
          final doc = controller.document.value;
          return Text(doc?.title ?? 'Document');
        }),
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.document.value == null) {
          return const Center(child: CircularProgressIndicator());
        }

        final doc = controller.document.value;
        if (doc == null) {
          return const Center(child: Text('Document not found'));
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _MetadataCard(document: doc),
              const SizedBox(height: 16),
              _StatusSection(controller: controller, document: doc),
              const SizedBox(height: 24),
              _DeleteButton(controller: controller),
            ],
          ),
        );
      }),
    );
  }
}

/// Card displaying document metadata.
class _MetadataCard extends StatelessWidget {
  final dynamic document;

  const _MetadataCard({required this.document});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    document.title,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                StatusBadge(status: document.status),
              ],
            ),
            const SizedBox(height: 16),
            _InfoRow(label: 'Filename', value: document.filename),
            const SizedBox(height: 8),
            _InfoRow(label: 'Type', value: document.contentType),
            const SizedBox(height: 8),
            _InfoRow(label: 'Size', value: document.formattedSize),
            const SizedBox(height: 8),
            _InfoRow(
              label: 'Uploaded',
              value: _formatDateTime(document.createdAt),
            ),
            const SizedBox(height: 8),
            _InfoRow(
              label: 'Updated',
              value: _formatDateTime(document.updatedAt),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDateTime(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final hour = date.hour > 12 ? date.hour - 12 : (date.hour == 0 ? 12 : date.hour);
    final period = date.hour >= 12 ? 'PM' : 'AM';
    final minute = date.minute.toString().padLeft(2, '0');
    return '${months[date.month - 1]} ${date.day}, ${date.year} · $hour:$minute $period';
  }
}

/// Label-value row for metadata display.
class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 80,
          child: Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Text(value, style: theme.textTheme.bodyMedium),
        ),
      ],
    );
  }
}

/// Shows different content depending on document status:
/// - pending: text field + process button
/// - processing: loading indicator
/// - ready: summary card
/// - failed: error message
class _StatusSection extends StatelessWidget {
  final DocumentDetailController controller;
  final dynamic document;

  const _StatusSection({
    required this.controller,
    required this.document,
  });

  @override
  Widget build(BuildContext context) {
    return switch (document.status as String) {
      'pending' => _ProcessSection(controller: controller),
      'processing' => _ProcessingIndicator(),
      'ready' => _SummaryCard(controller: controller),
      'failed' => _FailedCard(),
      _ => const SizedBox.shrink(),
    };
  }
}

/// Input field and button to submit text for processing.
class _ProcessSection extends StatelessWidget {
  final DocumentDetailController controller;
  final _textController = TextEditingController();

  _ProcessSection({required this.controller});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Process Document',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Paste or type the document text to generate embeddings and enable search.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _textController,
              maxLines: 6,
              decoration: const InputDecoration(
                hintText: 'Enter document text content...',
              ),
            ),
            const SizedBox(height: 12),
            Obx(() => SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: controller.isProcessing.value
                        ? null
                        : () {
                            final text = _textController.text.trim();
                            if (text.isNotEmpty) {
                              controller.processDocument(text);
                            }
                          },
                    child: controller.isProcessing.value
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Process'),
                  ),
                )),
          ],
        ),
      ),
    );
  }
}

/// Shown while the document is being processed.
class _ProcessingIndicator extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              'Processing document...',
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 4),
            Text(
              'Generating embeddings and summary. This may take a moment.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// Displays the AI-generated summary.
class _SummaryCard extends StatelessWidget {
  final DocumentDetailController controller;

  const _SummaryCard({required this.controller});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.auto_awesome,
                  size: 18,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Summary',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Obx(() {
              final text = controller.summary.value ??
                  controller.document.value?.summary;
              if (text == null || text.isEmpty) {
                return Text(
                  'No summary available.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                );
              }
              return Text(text, style: theme.textTheme.bodyMedium);
            }),
          ],
        ),
      ),
    );
  }
}

/// Shown when processing failed.
class _FailedCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      color: theme.colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.error_outline, color: theme.colorScheme.error),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Processing failed. You can try again or delete this document.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onErrorContainer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Red outlined delete button with confirmation dialog.
class _DeleteButton extends StatelessWidget {
  final DocumentDetailController controller;

  const _DeleteButton({required this.controller});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () => _confirmDelete(context),
        style: OutlinedButton.styleFrom(
          foregroundColor: theme.colorScheme.error,
          side: BorderSide(color: theme.colorScheme.error),
        ),
        icon: const Icon(Icons.delete_outline),
        label: const Text('Delete Document'),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    Get.dialog(
      AlertDialog(
        title: const Text('Delete Document?'),
        content: const Text(
          'This action cannot be undone. The document and all associated data will be permanently removed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              controller.deleteDocument();
            },
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
