import 'user.dart';

/// Statut d'une question.
enum QuestionStatus {
  open,
  answered,
  closed;

  String get apiValue => name;

  static QuestionStatus fromApi(String? v) => switch (v) {
        'answered' => QuestionStatus.answered,
        'closed' => QuestionStatus.closed,
        _ => QuestionStatus.open,
      };

  String get label => switch (this) {
        QuestionStatus.open => 'Ouverte',
        QuestionStatus.answered => 'Répondue',
        QuestionStatus.closed => 'Fermée',
      };
}

/// Question posée par un étudiant à un enseignant.
class Question {
  final String id;
  final String title;
  final String content;
  final String subject;
  final User author;
  final User? teacher;
  final QuestionStatus status;
  final List<Answer> answers;
  final int views;
  final DateTime createdAt;

  const Question({
    required this.id,
    required this.title,
    required this.content,
    required this.subject,
    required this.author,
    this.teacher,
    this.status = QuestionStatus.open,
    this.answers = const [],
    this.views = 0,
    required this.createdAt,
  });

  factory Question.fromJson(Map<String, dynamic> json) => Question(
        id: json['id'] as String,
        title: json['title'] as String,
        content: json['content'] as String,
        subject: json['subject'] as String,
        author: User.fromJson(json['author'] as Map<String, dynamic>),
        teacher: json['teacher'] != null
            ? User.fromJson(json['teacher'] as Map<String, dynamic>)
            : null,
        status: QuestionStatus.fromApi(json['status'] as String?),
        answers: (json['answers'] as List<dynamic>? ?? [])
            .map((e) => Answer.fromJson(e as Map<String, dynamic>))
            .toList(),
        views: json['views'] as int? ?? 0,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}

/// Réponse à une question (donnée par un enseignant).
class Answer {
  final String id;
  final String questionId;
  final User author;
  final String content;
  final bool accepted;
  final DateTime createdAt;

  const Answer({
    required this.id,
    required this.questionId,
    required this.author,
    required this.content,
    this.accepted = false,
    required this.createdAt,
  });

  factory Answer.fromJson(Map<String, dynamic> json) => Answer(
        id: json['id'] as String,
        questionId: json['questionId'] as String,
        author: User.fromJson(json['author'] as Map<String, dynamic>),
        content: json['content'] as String,
        accepted: json['accepted'] as bool? ?? false,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}