import '../entities/document.dart';

class DocumentFilter {
  final String? subject;
  final DocumentCategory? category;
  final String? search;

  const DocumentFilter({this.subject, this.category, this.search});

  Map<String, dynamic> toQuery() => {
        if (subject != null) 'subject': subject,
        if (category != null) 'category': category!.apiValue,
        if (search != null) 'q': search,
      };
}

abstract class DocumentRepository {
  Future<List<SharedDocument>> list({DocumentFilter? filter});
  Future<SharedDocument> getById(String id);
  Future<SharedDocument> upload({
    required String title,
    String? description,
    required DocumentCategory category,
    required String subject,
    required String filePath,
    required String fileType,
  });
  Future<void> delete(String id);
}