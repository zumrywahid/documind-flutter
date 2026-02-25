import 'package:get/get.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/models.dart';

/// A single message in the chat thread.
class ChatMessage {
  final String role; // 'user' or 'assistant'
  final String content;
  final List<SearchResult> sources;

  const ChatMessage({
    required this.role,
    required this.content,
    this.sources = const [],
  });

  bool get isUser => role == 'user';
  bool get isAssistant => role == 'assistant';
  bool get hasSources => sources.isNotEmpty;
}

/// Manages the document chat conversation.
class ChatController extends GetxController {
  final _api = Get.find<ApiClient>();

  final messages = <ChatMessage>[].obs;
  final isLoading = false.obs;
  final documents = <Document>[].obs;
  final selectedDocId = RxnString();

  @override
  void onInit() {
    super.onInit();
    fetchDocuments();
  }

  /// Load available documents for the selector dropdown.
  Future<void> fetchDocuments() async {
    try {
      final docs = await _api.getDocuments();
      documents.assignAll(docs);
    } on ApiException catch (e) {
      Get.snackbar('Error', e.message);
    } catch (_) {
      // Silently fail — user can still chat without the selector
    }
  }

  /// Send a message and get a response from the AI.
  Future<void> sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || isLoading.value) return;

    // Add user message
    messages.add(ChatMessage(role: 'user', content: trimmed));
    isLoading.value = true;

    try {
      final response = await _api.chat(
        trimmed,
        documentId: selectedDocId.value,
      );

      messages.add(ChatMessage(
        role: 'assistant',
        content: response.answer,
        sources: response.sources,
      ));
    } on ApiException catch (e) {
      messages.add(ChatMessage(
        role: 'assistant',
        content: 'Sorry, something went wrong: ${e.message}',
      ));
    } catch (_) {
      messages.add(ChatMessage(
        role: 'assistant',
        content: 'Failed to get a response. Please try again.',
      ));
    } finally {
      isLoading.value = false;
    }
  }

  void selectDocument(String? docId) {
    selectedDocId.value = docId;
  }
}
