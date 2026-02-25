import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controller/scanner_controller.dart';

class ScannerScreen extends StatelessWidget {
  const ScannerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ScannerController());
    final titleCtrl = TextEditingController();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Document'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
      ),
      body: Obx(() {
        if (controller.isUploading.value) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Uploading document...'),
              ],
            ),
          );
        }

        if (controller.selectedFile.value != null) {
          return _buildPreview(context, controller, titleCtrl);
        }

        return _buildOptions(context, controller);
      }),
    );
  }

  /// File source selection cards.
  Widget _buildOptions(BuildContext context, ScannerController controller) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          'Choose a source',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 8),
        Text(
          'Select how you want to add your document',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
        const SizedBox(height: 24),
        _OptionCard(
          icon: Icons.camera_alt,
          label: 'Take Photo',
          description: 'Capture a document with your camera',
          color: const Color(0xFF2563EB),
          onTap: controller.pickFromCamera,
        ),
        const SizedBox(height: 12),
        _OptionCard(
          icon: Icons.photo_library,
          label: 'Choose from Gallery',
          description: 'Pick an image from your photos',
          color: const Color(0xFF7C3AED),
          onTap: controller.pickFromGallery,
        ),
        const SizedBox(height: 12),
        _OptionCard(
          icon: Icons.upload_file,
          label: 'Pick File',
          description: 'Select a PDF or document file',
          color: const Color(0xFF0891B2),
          onTap: controller.pickFile,
        ),
      ],
    );
  }

  /// Preview of the selected file with title input and upload button.
  Widget _buildPreview(
    BuildContext context,
    ScannerController controller,
    TextEditingController titleCtrl,
  ) {
    final file = controller.selectedFile.value!;
    final isImage = _isImageFile(file.path);

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        // File preview
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: isImage
              ? Image.file(
                  file,
                  height: 260,
                  width: double.infinity,
                  fit: BoxFit.cover,
                )
              : Container(
                  height: 180,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.insert_drive_file,
                        size: 48,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Text(
                          file.path.split('/').last,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
        ),
        const SizedBox(height: 24),

        // Title field
        TextField(
          controller: titleCtrl,
          decoration: const InputDecoration(
            labelText: 'Document Title',
            hintText: 'Enter a title (optional)',
          ),
          textCapitalization: TextCapitalization.sentences,
        ),
        const SizedBox(height: 24),

        // Upload button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => controller.upload(
              titleCtrl.text.trim().isEmpty ? null : titleCtrl.text.trim(),
            ),
            icon: const Icon(Icons.cloud_upload_outlined),
            label: const Text('Upload Document'),
          ),
        ),
        const SizedBox(height: 12),

        // Clear button
        SizedBox(
          width: double.infinity,
          child: TextButton(
            onPressed: () {
              controller.clear();
              titleCtrl.clear();
            },
            child: const Text('Choose a different file'),
          ),
        ),
      ],
    );
  }

  bool _isImageFile(String path) {
    final ext = path.split('.').last.toLowerCase();
    return ['jpg', 'jpeg', 'png', 'gif', 'bmp', 'webp'].contains(ext);
  }
}

/// Selectable option card for picking a file source.
class _OptionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String description;
  final Color color;
  final VoidCallback onTap;

  const _OptionCard({
    required this.icon,
    required this.label,
    required this.description,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: color.withValues(alpha: 0.12),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      description,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
