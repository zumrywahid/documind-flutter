import 'package:get/get.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/models.dart';

/// Handles fetching, processing, and deleting a single document.
class DocumentDetailController extends GetxController {
  final _api = Get.find<ApiClient>();

  final document = Rxn<Document>();
  final isLoading = false.obs;
  final isProcessing = false.obs;
  final summary = RxnString();

  late final String documentId;

  @override
  void onInit() {
    super.onInit();
    documentId = Get.parameters['id'] ?? '';
    if (documentId.isNotEmpty) {
      fetchDocument();
    }
  }

  Future<void> fetchDocument() async {
    isLoading.value = true;
    try {
      document.value = await _api.getDocument(documentId);
      // Load summary if the document is ready
      if (document.value?.isReady == true) {
        _fetchSummary();
      }
    } on ApiException catch (e) {
      Get.snackbar('Error', e.message);
    } catch (e) {
      Get.snackbar('Error', 'Failed to load document');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _fetchSummary() async {
    try {
      summary.value = await _api.getDocumentSummary(documentId);
    } catch (_) {
      // Summary is optional, ignore errors
    }
  }

  Future<void> processDocument(String textContent) async {
    isProcessing.value = true;
    try {
      await _api.processDocument(documentId, textContent);
      Get.snackbar('Processing', 'Document submitted for processing');
      await fetchDocument();
    } on ApiException catch (e) {
      Get.snackbar('Error', e.message);
    } catch (e) {
      Get.snackbar('Error', 'Failed to process document');
    } finally {
      isProcessing.value = false;
    }
  }

  Future<void> deleteDocument() async {
    try {
      await _api.deleteDocument(documentId);
      Get.snackbar('Deleted', 'Document removed');
      Get.back();
    } on ApiException catch (e) {
      Get.snackbar('Error', e.message);
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete document');
    }
  }
}
