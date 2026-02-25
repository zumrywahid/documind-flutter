import 'dart:io';

import 'package:get/get.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/models.dart';

/// Manages the document list and upload operations.
class DocumentsController extends GetxController {
  final _api = Get.find<ApiClient>();

  final documents = <Document>[].obs;
  final isLoading = false.obs;
  final isUploading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchDocuments();
  }

  Future<void> fetchDocuments() async {
    isLoading.value = true;
    try {
      final result = await _api.getDocuments();
      documents.assignAll(result);
    } on ApiException catch (e) {
      Get.snackbar('Error', e.message);
    } catch (e) {
      Get.snackbar('Error', 'Failed to load documents');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> uploadDocument(File file, {String? title}) async {
    isUploading.value = true;
    try {
      await _api.uploadDocument(file, title: title);
      Get.snackbar('Success', 'Document uploaded');
      await fetchDocuments();
    } on ApiException catch (e) {
      Get.snackbar('Upload Failed', e.message);
    } catch (e) {
      Get.snackbar('Upload Failed', 'Something went wrong');
    } finally {
      isUploading.value = false;
    }
  }

  Future<void> deleteDocument(String id) async {
    try {
      await _api.deleteDocument(id);
      documents.removeWhere((d) => d.id == id);
      Get.snackbar('Deleted', 'Document removed');
    } on ApiException catch (e) {
      Get.snackbar('Error', e.message);
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete document');
    }
  }
}
