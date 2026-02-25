import 'package:flutter/material.dart';

/// Colored badge that reflects a document's processing status.
class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final (color, bg) = _colors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  (Color, Color) get _colors {
    return switch (status) {
      'pending' => (const Color(0xFFA16207), const Color(0xFFFEF3C7)),
      'processing' => (const Color(0xFF1D4ED8), const Color(0xFFDBEAFE)),
      'ready' => (const Color(0xFF15803D), const Color(0xFFDCFCE7)),
      'failed' => (const Color(0xFFDC2626), const Color(0xFFFEE2E2)),
      _ => (Colors.grey, Colors.grey.shade100),
    };
  }
}
