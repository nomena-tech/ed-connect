import 'package:flutter/foundation.dart';

import '../../domain/entities/document.dart';
import '../../domain/repositories/document_repository.dart';

class DocumentProvider extends ChangeNotifier {
  DocumentProvider(this._repo);

  final DocumentRepository _repo;

  List<SharedDocument> _documents = [];
  bool _loading = false;
  String? _error;
  DocumentFilter _filter = const DocumentFilter();

  List<SharedDocument> get documents => _documents;
  bool get isLoading => _loading;
  String? get error => _error;
  DocumentFilter get filter => _filter;

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _documents = await _repo.list(filter: _filter);
    } catch (e) {
      _error = e.toString();
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> setFilter(DocumentFilter filter) async {
    _filter = filter;
    await load();
  }

  Future<bool> upload({
    required String title,
    String? description,
    required DocumentCategory category,
    required String subject,
    required String filePath,
    required String fileType,
  }) async {
    try {
      final doc = await _repo.upload(
        title: title,
        description: description,
        category: category,
        subject: subject,
        filePath: filePath,
        fileType: fileType,
      );
      _documents = [doc, ..._documents];
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> delete(String id) async {
    try {
      await _repo.delete(id);
      _documents = _documents.where((d) => d.id != id).toList();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }
}