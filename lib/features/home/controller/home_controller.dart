import 'package:get/get.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/models.dart';

/// Manages state for the home dashboard screen.
class HomeController extends GetxController {
  final _api = Get.find<ApiClient>();

  final documents = <Document>[].obs;
  final isLoading = true.obs;

  int get totalCount => documents.length;

  int get readyCount =>
      documents.where((doc) => doc.isReady).length;

  int get processingCount =>
      documents.where((doc) => doc.isProcessing || doc.isPending).length;

  List<Document> get recentDocuments =>
      documents.take(5).toList();

  @override
  void onInit() {
    super.onInit();
    fetchDocuments();
  }

  Future<void> fetchDocuments() async {
    try {
      isLoading.value = true;
      final result = await _api.getDocuments();
      documents.assignAll(result);
    } on ApiException catch (e) {
      Get.snackbar('Error', e.message);
    } finally {
      isLoading.value = false;
    }
  }
}
