// lib/presentation/widgets/forms/file_picker.dart
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:open_file/open_file.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/colors.dart';
import '../../../theme/text_styles.dart';

class AppFilePicker extends StatefulWidget {
  final String label;
  final String? hintText;
  final List<String> allowedExtensions;
  final bool allowMultiple;
  final Function(List<PlatformFile>)? onFilesSelected;
  final Function(String)? onError;
  final bool isRequired;

  const AppFilePicker({
    super.key,
    required this.label,
    this.hintText,
    this.allowedExtensions = const [],
    this.allowMultiple = false,
    this.onFilesSelected,
    this.onError,
    this.isRequired = false,
  });

  @override
  State<AppFilePicker> createState() => _AppFilePickerState();
}

class _AppFilePickerState extends State<AppFilePicker> {
  List<PlatformFile> _selectedFiles = [];

  Future<void> _pickFiles() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: widget.allowedExtensions.isEmpty
            ? FileType.any
            : FileType.custom,
        allowedExtensions: widget.allowedExtensions.isEmpty
            ? null
            : widget.allowedExtensions,
        allowMultiple: widget.allowMultiple,
      );

      if (result != null) {
        setState(() {
          _selectedFiles = result.files;
        });
        widget.onFilesSelected?.call(_selectedFiles);
      }
    } catch (e) {
      widget.onError?.call('Erreur lors de la sélection des fichiers: $e');
    }
  }

  void _removeFile(int index) {
    setState(() {
      _selectedFiles.removeAt(index);
    });
    widget.onFilesSelected?.call(_selectedFiles);
  }

  void _openFile(PlatformFile file) async {
    if (file.path != null) {
      await OpenFile.open(file.path);
    }
  }

  String _getFileSizeString(int bytes, int decimals) {
    if (bytes <= 0) return "0 B";
    const suffixes = ["B", "KB", "MB", "GB", "TB", "PB", "EB", "ZB", "YB"];
    final i = (math.log(bytes) / math.log(1024)).floor();
    return '${(bytes / math.pow(1024, i)).toStringAsFixed(decimals)} ${suffixes[i]}';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: RichText(
              text: TextSpan(
                text: widget.label,
                style: AppTextStyles.labelMedium.copyWith(
                  color: AppColors.onSurface,
                ),
                children: [
                  if (widget.isRequired)
                    const TextSpan(
                      text: ' *',
                      style: TextStyle(
                        color: AppColors.error,
                      ),
                    ),
                ],
              ),
            ),
          ),
        OutlinedButton(
          onPressed: _pickFiles,
          style: OutlinedButton.styleFrom(
            backgroundColor: AppColors.gray100,
            foregroundColor: AppColors.primary,
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            side: const BorderSide(
              color: AppColors.primary,
              width: 1,
            ),
            shape: const RoundedRectangleBorder(
              borderRadius: AppTheme.borderRadiusMedium,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.attach_file, size: 18),
              const SizedBox(width: 8),
              Text(
                widget.hintText ?? 'Sélectionner des fichiers',
                style: AppTextStyles.labelMedium.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        if (_selectedFiles.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(
            'Fichiers sélectionnés:',
            style: AppTextStyles.labelMedium.copyWith(
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          ..._selectedFiles.asMap().entries.map((entry) {
            final index = entry.key;
            final file = entry.value;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.gray100,
                borderRadius: AppTheme.borderRadiusMedium,
                border: Border.all(
                  color: AppColors.gray300,
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _getFileIcon(file.extension),
                    size: 24,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          file.name,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.onSurface,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                        Text(
                          _getFileSizeString(file.size, 1),
                          style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.gray600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.visibility, size: 20),
                    onPressed: () => _openFile(file),
                    color: AppColors.primary,
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, size: 20),
                    onPressed: () => _removeFile(index),
                    color: AppColors.error,
                  ),
                ],
              ),
            );
          }),
        ],
        if (widget.isRequired && _selectedFiles.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'Au moins un fichier est requis',
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.error,
              ),
            ),
          ),
      ],
    );
  }

  IconData _getFileIcon(String? extension) {
    switch (extension?.toLowerCase()) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'doc':
      case 'docx':
        return Icons.description;
      case 'xls':
      case 'xlsx':
        return Icons.table_chart;
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'gif':
        return Icons.image;
      case 'mp4':
      case 'avi':
      case 'mov':
        return Icons.video_library;
      default:
        return Icons.insert_drive_file;
    }
  }
}
