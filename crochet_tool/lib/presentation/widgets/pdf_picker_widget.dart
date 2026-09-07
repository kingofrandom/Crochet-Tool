import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:crochet_tool/core/theme/app_theme.dart';

class PdfPickerWidget extends StatelessWidget {
  final Function(File?) onFileSelected;
  final String? currentFilePath;
  final String? currentFileUrl;

  const PdfPickerWidget({
    super.key,
    required this.onFileSelected,
    this.currentFilePath,
    this.currentFileUrl,
  });

  Future<void> _pickPdf(BuildContext context) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        final file = File(result.files.single.path!);
        onFileSelected(file);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error picking PDF: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasFile = currentFilePath != null || currentFileUrl != null;

    return GestureDetector(
      onTap: () => _pickPdf(context),
      child: Container(
        height: 120,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppTheme.surfaceWarmCream,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppTheme.textDarkCharcoal.withValues(alpha: 0.2),
          ),
        ),
        child: hasFile
            ? Stack(
                fit: StackFit.expand,
                children: [
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.picture_as_pdf,
                          size: 48,
                          color: AppTheme.primarySageGreen,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          currentFilePath != null
                              ? _getFileName(currentFilePath!)
                              : 'PDF Selected',
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.5),
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.edit, color: Colors.white),
                        onPressed: () => _pickPdf(context),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.red.withValues(alpha: 0.7),
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.white),
                        onPressed: () => onFileSelected(null),
                      ),
                    ),
                  ),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.picture_as_pdf_outlined,
                    size: 48,
                    color: AppTheme.textDarkCharcoal.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap to select PDF',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color:
                              AppTheme.textDarkCharcoal.withValues(alpha: 0.7),
                        ),
                  ),
                ],
              ),
      ),
    );
  }

  String _getFileName(String filePath) {
    final parts = filePath.split('/');
    return parts.last;
  }
}
