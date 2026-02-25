import 'package:get/get.dart';

import '../../features/home/presentation/home_screen.dart';
import '../../features/documents/presentation/documents_screen.dart';
import '../../features/documents/presentation/document_detail_screen.dart';
import '../../features/search/presentation/search_screen.dart';
import '../../features/chat/presentation/chat_screen.dart';
import '../../features/scanner/presentation/scanner_screen.dart';

/// Named routes for navigation.
class AppRoutes {
  static const home = '/';
  static const documents = '/documents';
  static const documentDetail = '/documents/:id';
  static const search = '/search';
  static const chat = '/chat';
  static const scanner = '/scanner';

  static final pages = [
    GetPage(name: home, page: () => const HomeScreen()),
    GetPage(name: documents, page: () => const DocumentsScreen()),
    GetPage(name: documentDetail, page: () => const DocumentDetailScreen()),
    GetPage(name: search, page: () => const SearchScreen()),
    GetPage(name: chat, page: () => const ChatScreen()),
    GetPage(name: scanner, page: () => const ScannerScreen()),
  ];
}
