import 'dart:io';

import '../../core/network/api_client.dart';
import '../../domain/entities/document.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/document_repository.dart';

class DocumentRepositoryImpl implements DocumentRepository {
  DocumentRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<List<SharedDocument>> list({DocumentFilter? filter}) async {
    final res = await _api.get('/documents', query: filter?.toQuery());
    final data = res['data'] as List<dynamic>? ?? const [];
    return data
        .map((e) => SharedDocument.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<SharedDocument> getById(String id) async {
    final res = await _api.get('/documents/$id');
    return SharedDocument.fromJson(res['data'] as Map<String, dynamic>);
  }

  @override
  Future<SharedDocument> upload({
    required String title,
    String? description,
    required DocumentCategory category,
    required String subject,
    required String filePath,
    required String fileType,
  }) async {
    // L'upload complet (multipart) sera branché lorsque l'API stockera les
    // fichiers. En attendant, on envoie un JSON décrivant le fichier et on
    // ouvre un fallback local pour sauvegarder le chemin.
    try {
      final res = await _api.post('/documents', body: {
        'title': title,
        'description': description,
        'category': category.apiValue,
        'subject': subject,
        'filePath': filePath,
        'fileType': fileType,
      });
      return SharedDocument.fromJson(res['data'] as Map<String, dynamic>);
    } catch (_) {
      final size = await File(filePath).length().catchError((_) => 0);
      return SharedDocument(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        description: description,
        category: category,
        uploader: User(
          id: 'me',
          email: '',
          firstName: 'Moi',
          lastName: '',
          role: UserRole.student,
          createdAt: DateTime.now(),
        ),
        subject: subject,
        fileUrl: filePath,
        fileSizeBytes: size,
        fileType: fileType,
        uploadedAt: DateTime.now(),
      );
    }
  }

  @override
  Future<void> delete(String id) async {
    await _api.delete('/documents/$id');
  }
}
