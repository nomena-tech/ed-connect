import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../domain/entities/document.dart';
import '../../../domain/repositories/document_repository.dart';
import '../../providers/document_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/search_filter.dart';
import '../../widgets/user_avatar.dart';
import 'pdf_viewer_screen.dart';

class DocumentsScreen extends StatefulWidget {
  const DocumentsScreen({super.key});

  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> {
  DocumentCategory? _category;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DocumentProvider>();

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => provider.load(),
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                0,
              ),
              sliver: SliverToBoxAdapter(
                child: SearchField(
                  hint: 'Rechercher un document…',
                  onChanged: (_) {},
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              sliver: SliverToBoxAdapter(
                child: FilterChipGroup<String>(
                  options: const [
                    'Toutes',
                    'Cours',
                    'Exercice',
                    'Examen',
                    'Référence',
                  ],
                  labelOf: (s) => s,
                  selected: 'Toutes',
                  onSelected: (v) {
                    setState(() {
                      _category = v == 'Toutes'
                          ? null
                          : DocumentCategory.values.firstWhere(
                              (c) => c.label == v,
                            );
                    });
                    provider.setFilter(DocumentFilter(category: _category));
                  },
                ),
              ),
            ),
            if (provider.isLoading)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CircularProgressIndicator()),
              )
            else if (provider.documents.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.folder_outlined,
                  title: 'Aucun document',
                  subtitle: 'Les documents partagés apparaîtront ici.',
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  0,
                  AppSpacing.md,
                  AppSpacing.xl,
                ),
                sliver: SliverList.separated(
                  itemCount: provider.documents.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (_, i) => _DocumentTile(
                    doc: provider.documents[i],
                  ),
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showUploadSheet(context),
        icon: const Icon(Icons.upload_file_rounded),
        label: const Text('Partager'),
      ),
    );
  }

  void _showUploadSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _UploadDocumentSheet(),
    );
  }
}

class _DocumentTile extends StatelessWidget {
  const _DocumentTile({required this.doc});

  final SharedDocument doc;

  IconData _iconForType() => switch (doc.fileType.toLowerCase()) {
        'pdf' => Icons.picture_as_pdf_rounded,
        'docx' || 'doc' => Icons.article_rounded,
        'pptx' || 'ppt' => Icons.slideshow_rounded,
        'png' || 'jpg' || 'jpeg' => Icons.image_rounded,
        _ => Icons.insert_drive_file_outlined,
      };

  Color _colorForType() => switch (doc.fileType.toLowerCase()) {
        'pdf' => AppColors.danger,
        'docx' || 'doc' => AppColors.primary,
        'pptx' || 'ppt' => AppColors.accent,
        'png' || 'jpg' || 'jpeg' => AppColors.success,
        _ => AppColors.textSecondary,
      };

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => PdfViewerScreen(
              source: doc.fileUrl,
              title: doc.title,
            ),
          ));
        },
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: _colorForType().withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(_iconForType(), color: _colorForType()),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      doc.title,
                      style: AppTypography.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${doc.subject} • ${doc.sizeFormatted}',
                      style: AppTypography.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        UserAvatar(
                          initials: doc.uploader.initials,
                          userId: doc.uploader.id,
                          size: 20,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          doc.uploader.fullName,
                          style: AppTypography.labelSmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.download_rounded,
                color: AppColors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UploadDocumentSheet extends StatefulWidget {
  const _UploadDocumentSheet();

  @override
  State<_UploadDocumentSheet> createState() => _UploadDocumentSheetState();
}

class _UploadDocumentSheetState extends State<_UploadDocumentSheet> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _path = TextEditingController(text: '/storage/emulated/0/Download/cours.pdf');
  DocumentCategory _category = DocumentCategory.course;
  String _subject = 'Informatique';

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _path.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await context.read<DocumentProvider>().upload(
          title: _title.text.trim(),
          description: _description.text.trim(),
          category: _category,
          subject: _subject,
          filePath: _path.text.trim(),
          fileType: 'pdf',
        );
    if (!mounted) return;
    if (ok) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Partager un document',
                  style: AppTypography.headlineSmall),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _title,
                decoration: const InputDecoration(labelText: 'Titre'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Requis' : null,
              ),
              const SizedBox(height: AppSpacing.sm),
              DropdownButtonFormField<DocumentCategory>(
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Catégorie'),
                items: DocumentCategory.values
                    .map((c) =>
                        DropdownMenuItem(value: c, child: Text(c.label)))
                    .toList(),
                onChanged: (v) =>
                    setState(() => _category = v ?? _category),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _path,
                decoration: const InputDecoration(
                  labelText: 'Chemin du fichier',
                  helperText: 'Sélectionnez un fichier avec le bouton ci-dessous',
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              OutlinedButton.icon(
                onPressed: () {
                  // TODO : intégrer un file_picker ici (image_picker / file_picker).
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Sélection de fichier — brancher file_picker ici.',
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.attach_file_rounded),
                label: const Text('Choisir un fichier'),
              ),
              const SizedBox(height: AppSpacing.md),
              ElevatedButton(
                onPressed: _submit,
                child: const Text('Partager'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}