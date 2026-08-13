import 'user.dart';

/// Catégorie de document.
enum DocumentCategory {
  course,
  exercise,
  exam,
  reference,
  other;

  String get apiValue => name;

  static DocumentCategory fromApi(String? v) => switch (v) {
        'exercise' => DocumentCategory.exercise,
        'exam' => DocumentCategory.exam,
        'reference' => DocumentCategory.reference,
        'other' => DocumentCategory.other,
        _ => DocumentCategory.course,
      };

  String get label => switch (this) {
        DocumentCategory.course => 'Cours',
        DocumentCategory.exercise => 'Exercice',
        DocumentCategory.exam => 'Examen',
        DocumentCategory.reference => 'Référence',
        DocumentCategory.other => 'Autre',
      };
}

/// Document partagé sur la plateforme.
class SharedDocument {
  final String id;
  final String title;
  final String? description;
  final DocumentCategory category;
  final User uploader;
  final String subject;
  final String fileUrl;
  final int fileSizeBytes;
  final String fileType; // pdf, docx, png, ...
  final DateTime uploadedAt;

  const SharedDocument({
    required this.id,
    required this.title,
    this.description,
    required this.category,
    required this.uploader,
    required this.subject,
    required this.fileUrl,
    required this.fileSizeBytes,
    required this.fileType,
    required this.uploadedAt,
  });

  String get sizeFormatted => _formatSize(fileSizeBytes);

  String _formatSize(int bytes) {
    const units = ['o', 'Ko', 'Mo', 'Go'];
    var size = bytes.toDouble();
    var unit = 0;
    while (size >= 1024 && unit < units.length - 1) {
      size /= 1024;
      unit++;
    }
    return '${size.toStringAsFixed(unit == 0 ? 0 : 1)} ${units[unit]}';
  }

  factory SharedDocument.fromJson(Map<String, dynamic> json) =>
      SharedDocument(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String?,
        category: DocumentCategory.fromApi(json['category'] as String?),
        uploader: User.fromJson(json['uploader'] as Map<String, dynamic>),
        subject: json['subject'] as String,
        fileUrl: json['fileUrl'] as String,
        fileSizeBytes: json['fileSizeBytes'] as int? ?? 0,
        fileType: json['fileType'] as String? ?? 'pdf',
        uploadedAt: DateTime.parse(json['uploadedAt'] as String),
      );
}