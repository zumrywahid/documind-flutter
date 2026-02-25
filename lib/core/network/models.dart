/// Domain models matching the Go backend API responses.

class Document {
  final String id;
  final String title;
  final String filename;
  final String contentType;
  final int size;
  final String? summary;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  Document({
    required this.id,
    required this.title,
    required this.filename,
    required this.contentType,
    required this.size,
    this.summary,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Document.fromJson(Map<String, dynamic> json) {
    return Document(
      id: json['id'] as String,
      title: json['title'] as String,
      filename: json['filename'] as String,
      contentType: json['content_type'] as String,
      size: json['size'] as int,
      summary: json['summary'] as String?,
      status: json['status'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  bool get isPending => status == 'pending';
  bool get isProcessing => status == 'processing';
  bool get isReady => status == 'ready';
  bool get isFailed => status == 'failed';

  String get formattedSize {
    if (size < 1024) return '$size B';
    if (size < 1024 * 1024) return '${(size / 1024).toStringAsFixed(1)} KB';
    return '${(size / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

class SearchResult {
  final String documentId;
  final String chunkId;
  final String content;
  final double score;
  final Document? document;

  SearchResult({
    required this.documentId,
    required this.chunkId,
    required this.content,
    required this.score,
    this.document,
  });

  factory SearchResult.fromJson(Map<String, dynamic> json) {
    return SearchResult(
      documentId: json['document_id'] as String,
      chunkId: json['chunk_id'] as String,
      content: json['content'] as String,
      score: (json['score'] as num).toDouble(),
      document: json['document'] != null
          ? Document.fromJson(json['document'] as Map<String, dynamic>)
          : null,
    );
  }

  int get scorePercent => (score * 100).round();
}

class ChatResponse {
  final String answer;
  final List<SearchResult> sources;

  ChatResponse({required this.answer, required this.sources});

  factory ChatResponse.fromJson(Map<String, dynamic> json) {
    return ChatResponse(
      answer: json['answer'] as String,
      sources: (json['sources'] as List?)
              ?.map((e) => SearchResult.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}
