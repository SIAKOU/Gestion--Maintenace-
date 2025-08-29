// lib/presentation/pages/reports/report_detail_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bLoc.dart';
import 'package:maintenance_pro/domain/entities/report_entity.dart';
import 'package:maintenance_pro/presentation/blocs/report/report_bloc.dart';
import 'package:maintenance_pro/presentation/blocs/report/report_event.dart';
import 'package:maintenance_pro/presentation/blocs/report/report_state.dart';
import 'package:maintenance_pro/presentation/widgets/common/app_appbar.dart';
import 'package:maintenance_pro/presentation/widgets/common/error_widget.dart';
import 'package:maintenance_pro/presentation/widgets/common/loading_indicator.dart';
import 'package:maintenance_pro/presentation/widgets/common/image_viewer.dart';
import 'package:maintenance_pro/theme/app_theme.dart';
import 'package:maintenance_pro/theme/colors.dart';
import 'package:maintenance_pro/theme/text_styles.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class ReportDetailPage extends StatefulWidget {
  final String reportId;

  const ReportDetailPage({super.key, required this.reportId});

  @override
  State<ReportDetailPage> createState() => _ReportDetailPageState();
}

class _ReportDetailPageState extends State<ReportDetailPage> {
  @override
  void initState() {
    super.initState();
    _loadReportDetail();
  }

  void _loadReportDetail() {
    context.read<ReportBloc>().add(LoadReportDetail(widget.reportId));
  }

  void _deleteReport() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirmer la suppression'),
          content: const Text('Êtes-vous sûr de vouloir supprimer ce rapport ? Cette action est irréversible.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                context.read<ReportBloc>().add(DeleteReport(widget.reportId));
                Navigator.pop(context);
              },
              child: const Text('Supprimer', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  void _submitReport() {
    context.read<ReportBloc>().add(SubmitReport(widget.reportId));
  }

  void _openImage(String imageUrl) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ImageViewer(imageUrl: imageUrl),
      ),
    );
  }

  Future<void> _openFile(String fileUrl) async {
    final Uri url = Uri.parse(fileUrl);
    if (!await launchUrl(url)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible d\'ouvrir le fichier')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppAppBar(
        title: 'Détails du Rapport',
        showBackButton: true,
      ),
      body: BlocConsumer<ReportBloc, ReportState>(
        listener: (context, state) {
          if (state is ReportOperationSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
            if (state.operation == 'delete') {
              Navigator.pop(context);
            }
          }
          
          if (state is ReportError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        builder: (context, state) {
          if (state is ReportDetailLoading) {
            return const PageLoading(message: 'Chargement du rapport...');
          }

          if (state is ReportError && state.report == null) {
            return AppErrorWidget(
              message: state.message,
              onRetry: _loadReportDetail,
            );
          }

          final report = state.report;
          if (report == null) {
            return const AppErrorWidget(
              message: 'Rapport non trouvé',
              onRetry: null,
            );
          }

          return _buildReportDetail(report);
        },
      ),
    );
  }

  Widget _buildReportDetail(ReportEntity report) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête avec statut
          _buildHeaderSection(report),
          const SizedBox(height: 24),

          // Informations de base
          _buildBasicInfoSection(report),
          const SizedBox(height: 24),

          // Description
          if (report.description != null) _buildDescriptionSection(report),
          if (report.description != null) const SizedBox(height: 24),

          // Pièces jointes
          if (report.attachments?.isNotEmpty ?? false)
            _buildAttachmentsSection(report),
          if (report.attachments?.isNotEmpty ?? false)
            const SizedBox(height: 24),

          // Actions
          _buildActionButtons(report),
        ],
      ),
    );
  }

  Widget _buildHeaderSection(ReportEntity report) {
    final statusColor = _getStatusColor(report.status);
    final statusText = _getStatusText(report.status);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        borderRadius: AppTheme.borderRadiusMedium,
        border: Border.all(color: statusColor.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(
            _getStatusIcon(report.status),
            color: statusColor,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  report.title,
                  style: AppTextStyles.titleLarge.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  statusText,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBasicInfoSection(ReportEntity report) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Informations du rapport',
          style: AppTextStyles.titleMedium.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        _InfoRow(
          icon: Icons.build,
          label: 'Machine',
          value: report.machineName ?? 'Non spécifiée',
        ),
        const SizedBox(height: 12),
        _InfoRow(
          icon: Icons.person,
          label: 'Technicien',
          value: report.technicianName ?? 'Non spécifié',
        ),
        const SizedBox(height: 12),
        _InfoRow(
          icon: Icons.category,
          label: 'Type de travail',
          value: report.workType ?? 'Non spécifié',
        ),
        const SizedBox(height: 12),
        _InfoRow(
          icon: Icons.calendar_today,
          label: 'Créé le',
          value: DateFormat('dd/MM/yyyy HH:mm').format(report.createdAt),
        ),
        if (report.completedAt != null) const SizedBox(height: 12),
        if (report.completedAt != null)
          _InfoRow(
            icon: Icons.check_circle,
            label: 'Terminé le',
            value: DateFormat('dd/MM/yyyy HH:mm').format(report.completedAt!),
          ),
      ],
    );
  }

  Widget _buildDescriptionSection(ReportEntity report) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Description',
          style: AppTextStyles.titleMedium.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          report.description!,
          style: AppTextStyles.bodyMedium,
        ),
      ],
    );
  }

  Widget _buildAttachmentsSection(ReportEntity report) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Pièces jointes (${report.attachments!.length})',
          style: AppTextStyles.titleMedium.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: report.attachments!.map((attachment) {
            return _AttachmentItem(
              attachment: attachment,
              onImageTap: _openImage,
              onFileTap: _openFile,
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildActionButtons(ReportEntity report) {
    return Row(
      children: [
        if (report.status == 'draft')
          Expanded(
            child: ElevatedButton(
              onPressed: _submitReport,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.success,
                foregroundColor: AppColors.onPrimary,
              ),
              child: const Text('Soumettre'),
            ),
          ),
        if (report.status == 'draft') const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton(
            onPressed: _deleteReport,
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.error),
            ),
            child: const Text(
              'Supprimer',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ),
      ],
    );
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
        return 'Soumis pour approbation';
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

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'draft':
        return Icons.edit;
      case 'submitted':
        return Icons.send;
      case 'approved':
        return Icons.check_circle;
      case 'rejected':
        return Icons.cancel;
      case 'archived':
        return Icons.archive;
      default:
        return Icons.description;
    }
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 20,
          color: AppColors.gray600,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyles.labelMedium.copyWith(
                  color: AppColors.gray600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AttachmentItem extends StatelessWidget {
  final ReportAttachmentEntity attachment;
  final Function(String) onImageTap;
  final Function(String) onFileTap;

  const _AttachmentItem({
    required this.attachment,
    required this.onImageTap,
    required this.onFileTap,
  });

  @override
  Widget build(BuildContext context) {
    final isImage = attachment.fileType?.toLowerCase().contains('image') ?? false;
    final fileName = attachment.fileUrl.split('/').last;

    return GestureDetector(
      onTap: () => isImage ? onImageTap(attachment.fileUrl) : onFileTap(attachment.fileUrl),
      child: Container(
        width: 100,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.gray100,
          borderRadius: AppTheme.borderRadiusMedium,
          border: Border.all(color: AppColors.gray300),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isImage ? Icons.image : Icons.insert_drive_file,
              size: 32,
              color: AppColors.gray600,
            ),
            const SizedBox(height: 4),
            Text(
              fileName.length > 15 ? '${fileName.substring(0, 12)}...' : fileName,
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.gray600,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
