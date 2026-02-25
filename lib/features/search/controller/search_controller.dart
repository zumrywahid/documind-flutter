import 'package:get/get.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/models.dart';

/// Handles semantic search across all documents.
/// Named DocSearchController to avoid conflict with Flutter's SearchController.
class DocSearchController extends GetxController {
  final _api = Get.find<ApiClient>();

  final query = ''.obs;
  final results = <SearchResult>[].obs;
  final isLoading = false.obs;
  final hasSearched = false.obs;

  Future<void> search(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    query.value = trimmed;
    isLoading.value = true;
    hasSearched.value = true;

    try {
      final data = await _api.search(trimmed);
      results.assignAll(data);
    } on ApiException catch (e) {
      Get.snackbar('Search failed', e.message);
    } catch (_) {
      Get.snackbar('Error', 'Something went wrong. Please try again.');
    } finally {
      isLoading.value = false;
    }
  }
}
