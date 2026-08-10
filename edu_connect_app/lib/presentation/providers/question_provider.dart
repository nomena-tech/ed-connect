import 'package:flutter/foundation.dart';

import '../../domain/entities/question.dart';
import '../../domain/repositories/question_repository.dart';

/// Gère la liste des questions, le filtre courant et le détail chargé.
class QuestionProvider extends ChangeNotifier {
  QuestionProvider(this._repo);

  final QuestionRepository _repo;

  List<Question> _questions = [];
  bool _loading = false;
  String? _error;
  QuestionFilter _filter = const QuestionFilter();

  List<Question> get questions => _questions;
  bool get isLoading => _loading;
  String? get error => _error;
  QuestionFilter get filter => _filter;

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _questions = await _repo.list(filter: _filter);
    } catch (e) {
      _error = e.toString();
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> setFilter(QuestionFilter filter) async {
    _filter = filter;
    await load();
  }

  Future<Question?> getById(String id) async {
    try {
      return await _repo.getById(id);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<bool> create({
    required String title,
    required String content,
    required String subject,
    String? teacherId,
  }) async {
    try {
      final created = await _repo.create(
        title: title,
        content: content,
        subject: subject,
        teacherId: teacherId,
      );
      _questions = [created, ..._questions];
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> addAnswer({
    required String questionId,
    required String content,
  }) async {
    try {
      final answer = await _repo.addAnswer(
        questionId: questionId,
        content: content,
      );
      final idx = _questions.indexWhere((q) => q.id == questionId);
      if (idx >= 0) {
        final q = _questions[idx];
        _questions[idx] = Question(
          id: q.id,
          title: q.title,
          content: q.content,
          subject: q.subject,
          author: q.author,
          teacher: q.teacher,
          status: q.status,
          answers: [...q.answers, answer],
          views: q.views,
          createdAt: q.createdAt,
        );
      }
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }
}