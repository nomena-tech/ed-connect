import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';

/// Viewer PDF intégré.
/// - Pour un chemin local (`/data/.../file.pdf`), ouvre directement.
/// - Pour une URL distante, télécharge dans le cache avant d'ouvrir.
class PdfViewerScreen extends StatefulWidget {
  const PdfViewerScreen({
    super.key,
    required this.source,
    required this.title,
  });

  /// Soit un chemin de fichier local, soit une URL HTTP(S).
  final String source;
  final String title;

  @override
  State<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends State<PdfViewerScreen> {
  String? _localPath;
  bool _downloading = true;
  String? _error;
  int _pages = 0;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _prepare();
  }

  Future<void> _prepare() async {
    try {
      if (widget.source.startsWith('http')) {
        final dir = await getTemporaryDirectory();
        final file = File('${dir.path}/${widget.title}.pdf');
        if (!await file.exists()) {
          final res = await http.get(Uri.parse(widget.source));
          await file.writeAsBytes(res.bodyBytes);
        }
        _localPath = file.path;
      } else {
        _localPath = widget.source;
      }
    } catch (e) {
      _error = e.toString();
    }
    if (mounted) {
      setState(() => _downloading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title, overflow: TextOverflow.ellipsis),
        actions: [
          if (_pages > 0)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.md),
              child: Center(
                child: Text(
                  '${_currentPage + 1} / $_pages',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ),
            ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_downloading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Text('Impossible d\'ouvrir le document : $_error'),
        ),
      );
    }
    if (_localPath == null) {
      return const Center(child: Text('Aucun fichier sélectionné'));
    }

    return PDFView(
      filePath: _localPath!,
      enableSwipe: true,
      autoSpacing: true,
      pageFling: true,
      onRender: (pages) => setState(() => _pages = pages ?? 0),
      onPageChanged: (page, _) =>
          setState(() => _currentPage = page ?? 0),
      onError: (error) => setState(() => _error = error.toString()),
    );
  }
}