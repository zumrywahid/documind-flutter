import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

import 'models.dart';

/// HTTP client for the DocuMind backend API.
class ApiClient {
  final String baseUrl;
  final http.Client _client;

  ApiClient({this.baseUrl = 'http://localhost:8080'})
      : _client = http.Client();

  // Documents

  Future<List<Document>> getDocuments({int limit = 20, int offset = 0}) async {
    final data = await _get('/api/v1/documents?limit=$limit&offset=$offset');
    return (data as List).map((e) => Document.fromJson(e)).toList();
  }

  Future<Document> getDocument(String id) async {
    final data = await _get('/api/v1/documents/$id');
    return Document.fromJson(data);
  }

  Future<Document> uploadDocument(File file, {String? title}) async {
    final uri = Uri.parse('$baseUrl/api/v1/documents');
    final request = http.MultipartRequest('POST', uri);
    request.files.add(await http.MultipartFile.fromPath('file', file.path));
    if (title != null) request.fields['title'] = title;

    final streamedResponse = await _client.send(request);
    final body = await streamedResponse.stream.bytesToString();
    final json = jsonDecode(body) as Map<String, dynamic>;

    if (json['success'] != true) {
      throw ApiException(json['error'] ?? 'Upload failed');
    }
    return Document.fromJson(json['data']);
  }

  Future<void> deleteDocument(String id) async {
    await _delete('/api/v1/documents/$id');
  }

  Future<void> processDocument(String id, String textContent) async {
    await _post('/api/v1/documents/$id/process', {
      'text_content': textContent,
    });
  }

  Future<String> getDocumentSummary(String id) async {
    final data = await _get('/api/v1/documents/$id/summary');
    return data['summary'] as String;
  }

  // Search

  Future<List<SearchResult>> search(String query, {int limit = 10}) async {
    final data = await _post('/api/v1/search', {
      'query': query,
      'limit': limit,
    });
    return (data as List).map((e) => SearchResult.fromJson(e)).toList();
  }

  // Chat

  Future<ChatResponse> chat(String message, {String? documentId}) async {
    final body = <String, dynamic>{'message': message};
    if (documentId != null) body['document_id'] = documentId;

    final data = await _post('/api/v1/chat', body);
    return ChatResponse.fromJson(data);
  }

  // HTTP helpers

  Future<dynamic> _get(String path) async {
    final response = await _client.get(Uri.parse('$baseUrl$path'));
    return _handleResponse(response);
  }

  Future<dynamic> _post(String path, Map<String, dynamic> body) async {
    final response = await _client.post(
      Uri.parse('$baseUrl$path'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );
    return _handleResponse(response);
  }

  Future<void> _delete(String path) async {
    final response = await _client.delete(Uri.parse('$baseUrl$path'));
    _handleResponse(response);
  }

  dynamic _handleResponse(http.Response response) {
    final json = jsonDecode(response.body) as Map<String, dynamic>;

    if (json['success'] != true) {
      throw ApiException(json['error'] ?? 'Request failed');
    }

    return json['data'];
  }
}

class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}
