import '../../core/network/api_client.dart';
import '../../domain/entities/question.dart';
import '../../domain/repositories/question_repository.dart';

class QuestionRepositoryImpl implements QuestionRepository {
  QuestionRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<List<Question>> list({QuestionFilter? filter, int page = 1}) async {
    final query = {
      ...?filter?.toQuery(),
      'page': page,
    };
    final res = await _api.get('/questions', query: query);
    final data = res['data'] as List<dynamic>? ?? const [];
    return data
        .map((e) => Question.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<Question> getById(String id) async {
    final res = await _api.get('/questions/$id');
    return Question.fromJson(res['data'] as Map<String, dynamic>);
  }

  @override
  Future<Question> create({
    required String title,
    required String content,
    required String subject,
    String? teacherId,
  }) async {
    final res = await _api.post('/questions', body: {
      'title': title,
      'content': content,
      'subject': subject,
      if (teacherId != null) 'teacherId': teacherId,
    });
    return Question.fromJson(res['data'] as Map<String, dynamic>);
  }

  @override
  Future<Question> update(String id, {String? title, String? content}) async {
    final res = await _api.patch('/questions/$id', body: {
      if (title != null) 'title': title,
      if (content != null) 'content': content,
    });
    return Question.fromJson(res['data'] as Map<String, dynamic>);
  }

  @override
  Future<void> delete(String id) async {
    await _api.delete('/questions/$id');
  }

  @override
  Future<Answer> addAnswer({
    required String questionId,
    required String content,
  }) async {
    final res = await _api.post('/questions/$questionId/answers', body: {
      'content': content,
    });
    return Answer.fromJson(res['data'] as Map<String, dynamic>);
  }

  @override
  Future<Answer> acceptAnswer({
    required String questionId,
    required String answerId,
  }) async {
    final res = await _api.post(
      '/questions/$questionId/answers/$answerId/accept',
    );
    return Answer.fromJson(res['data'] as Map<String, dynamic>);
  }
}
