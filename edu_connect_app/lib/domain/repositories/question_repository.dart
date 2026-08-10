import '../entities/question.dart';

class QuestionFilter {
  final String? subject;
  final QuestionStatus? status;
  final String? search;
  final String? authorId;
  final String? teacherId;

  const QuestionFilter({
    this.subject,
    this.status,
    this.search,
    this.authorId,
    this.teacherId,
  });

  Map<String, dynamic> toQuery() => {
        if (subject != null) 'subject': subject,
        if (status != null) 'status': status!.apiValue,
        if (search != null) 'q': search,
        if (authorId != null) 'authorId': authorId,
        if (teacherId != null) 'teacherId': teacherId,
      };
}

abstract class QuestionRepository {
  Future<List<Question>> list({QuestionFilter? filter, int page = 1});
  Future<Question> getById(String id);
  Future<Question> create({
    required String title,
    required String content,
    required String subject,
    String? teacherId,
  });
  Future<Question> update(String id, {String? title, String? content});
  Future<void> delete(String id);

  Future<Answer> addAnswer({
    required String questionId,
    required String content,
  });
  Future<Answer> acceptAnswer({
    required String questionId,
    required String answerId,
  });
}