import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/network/api_client.dart';
import '../../../core/routes/app_routes.dart';

/// Handles file selection and upload for the scanner screen.
class ScannerController extends GetxController {
  final _api = Get.find<ApiClient>();
  final _imagePicker = ImagePicker();

  final selectedFile = Rxn<File>();
  final isUploading = false.obs;

  /// Capture a photo using the camera.
  Future<void> pickFromCamera() async {
    final image = await _imagePicker.pickImage(
      source: ImageSource.camera,
      imageQuality: 85,
    );
    if (image != null) {
      selectedFile.value = File(image.path);
    }
  }

  /// Pick an image from the photo gallery.
  Future<void> pickFromGallery() async {
    final image = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (image != null) {
      selectedFile.value = File(image.path);
    }
  }

  /// Pick a document file (PDF, etc.).
  Future<void> pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'png', 'jpg', 'jpeg', 'doc', 'docx'],
    );
    if (result != null && result.files.single.path != null) {
      selectedFile.value = File(result.files.single.path!);
    }
  }

  /// Upload the selected file to the server.
  Future<void> upload(String? title) async {
    final file = selectedFile.value;
    if (file == null) return;

    try {
      isUploading.value = true;
      await _api.uploadDocument(file, title: title);
      Get.snackbar('Success', 'Document uploaded');
      Get.offAllNamed(AppRoutes.documents);
    } on ApiException catch (e) {
      Get.snackbar('Upload Failed', e.message);
    } finally {
      isUploading.value = false;
    }
  }

  /// Clear the current selection.
  void clear() {
    selectedFile.value = null;
  }
}
