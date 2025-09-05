// lib/presentation/widgets/cards/report_card.dart
// ignore_for_file: unnecessary_null_comparison

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../domain/entities/report_entity.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/colors.dart';
import '../../../theme/text_styles.dart';

class ReportCard extends StatelessWidget {
  final ReportEntity report;
  final VoidCallback? onTap;
  final bool showMachineInfo;
  final bool showTechnicianInfo;

  const ReportCard({
    super.key,
    required this.report,
    this.onTap,
    this.showMachineInfo = true,
    this.showTechnicianInfo = true,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor(report.status);
    final hasAttachments = report.attachments?.isNotEmpty ?? false;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: onTap,
        borderRadius: AppTheme.borderRadiusMedium,
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacingMedium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // En-tête avec titre et statut
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      report.title,
                      style: AppTextStyles.titleMedium.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: AppTheme.borderRadiusSmall,
                      border: Border.all(
                        color: statusColor.withValues(alpha: 0.3),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      _getStatusText(report.status),
                      style: AppTextStyles.labelSmall.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Informations principales
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (showMachineInfo && report.machineName != null)
                    Text(
                      report.machineName!,
                      style: AppTextStyles.bodyMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  Text(
                    'Créé: ${DateFormat('dd/MM/yyyy HH:mm').format(report.createdAt)}',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.gray600,
                    ),
                  ),
                  if (report.completedAt != null)
                    Text(
                      'Terminé: ${DateFormat('dd/MM/yyyy HH:mm').format(report.completedAt!)}',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.gray600,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              // Description
              if (report.description != null)
                Text(
                  report.description!,
                  style: AppTextStyles.bodySmall,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              const SizedBox(height: 12),
              // Métadonnées et pièces jointes
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  if (report.workType != null && report.workType.isNotEmpty)
                    _InfoChip(
                      icon: Icons.category,
                      text: report.workType,
                      color: AppColors.getWorkTypeColor(report.workType),
                    ),
                  if (showTechnicianInfo && report.technicianName != null)
                    _InfoChip(
                      icon: Icons.person,
                      text: report.technicianName!,
                    ),
                  if (hasAttachments)
                    _InfoChip(
                      icon: Icons.attach_file,
                      text: '${report.attachments!.length} pièce(s) jointe(s)',
                    ),
                ],
              ),
              // Aperçu des images
              if (hasAttachments && _hasImageAttachments(report.attachments!))
                const SizedBox(height: 12),
              if (hasAttachments && _hasImageAttachments(report.attachments!))
                SizedBox(
                  height: 60,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: _getImagePreviews(report.attachments!),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  bool _hasImageAttachments(List<ReportAttachmentEntity> attachments) {
    return attachments.any((attachment) =>
        attachment.fileType?.toLowerCase().contains('image') ?? false);
  }

  List<Widget> _getImagePreviews(List<ReportAttachmentEntity> attachments) {
    final imageAttachments = attachments.where((attachment) =>
        attachment.fileType?.toLowerCase().contains('image') ?? false);

    return imageAttachments.take(3).map((attachment) {
      return Container(
        width: 60,
        height: 60,
        margin: const EdgeInsets.only(right: 8),
        decoration: BoxDecoration(
          borderRadius: AppTheme.borderRadiusSmall,
          image: DecorationImage(
            image: CachedNetworkImageProvider(attachment.fileUrl),
            fit: BoxFit.cover,
          ),
        ),
      );
    }).toList();
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'draft':
        return AppColors.gray600;
      case 'submitted':
        return AppColors.info;
      case 'approved':
        return AppColors.success;
      case 'rejected':
        return AppColors.error;
      case 'archived':
        return AppColors.gray500;
      default:
        return AppColors.gray500;
    }
  }

  String _getStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'draft':
        return 'Brouillon';
      case 'submitted':
        return 'Soumis';
      case 'approved':
        return 'Approuvé';
      case 'rejected':
        return 'Rejeté';
      case 'archived':
        return 'Archivé';
      default:
        return status;
    }
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color? color;

  const _InfoChip({
    required this.icon,
    required this.text,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: const BoxDecoration(
        color: AppColors.gray100,
        borderRadius: AppTheme.borderRadiusSmall,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: color ?? AppColors.gray600,
          ),
          const SizedBox(width: 4),
          Text(
            text,
            style: AppTextStyles.labelSmall.copyWith(
              color: color ?? AppColors.gray600,
            ),
          ),
        ],
      ),
    );
  }
}
