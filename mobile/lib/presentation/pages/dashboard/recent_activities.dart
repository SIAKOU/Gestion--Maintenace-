// lib/presentation/widgets/dashboard/recent_activities.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:maintenance_pro/domain/entities/maintenance_entity.dart';
import 'package:maintenance_pro/domain/entities/report_entity.dart';
import 'package:maintenance_pro/presentation/blocs/maintenance/maintenance_bloc.dart';
import 'package:maintenance_pro/presentation/blocs/report/report_bloc.dart';
import 'package:maintenance_pro/theme/app_theme.dart';
import 'package:maintenance_pro/theme/colors.dart';
import 'package:maintenance_pro/theme/text_styles.dart';
import 'package:intl/intl.dart';

class RecentActivities extends StatelessWidget {
  final int limit;

  const RecentActivities({
    super.key,
    this.limit = 10,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocBuilder(
      builders: [
        BlocBuilder<MaintenanceBloc, MaintenanceState>(
          builder: (context, maintenanceState) {
            return BlocBuilder<ReportBloc, ReportState>(
              builder: (context, reportState) {
                if (maintenanceState is MaintenanceLoading ||
                    reportState is ReportLoading) {
                  return _buildLoadingState();
                }

                if (maintenanceState is MaintenanceLoaded &&
                    reportState is ReportLoaded) {
                  final activities = _combineAndSortActivities(
                    maintenanceState.maintenanceTasks,
                    reportState.reports,
                  );

                  if (activities.isEmpty) {
                    return _buildEmptyState();
                  }

                  return _buildActivitiesList(activities.take(limit).toList());
                }

                if (maintenanceState is MaintenanceError ||
                    reportState is ReportError) {
                  return _buildErrorState();
                }

                return Container();
              },
            );
          },
        ),
      ],
      builder: (context, states) => states[0] as Widget,
    );
  }

  List<ActivityItem> _combineAndSortActivities(
    List<MaintenanceEntity> maintenanceTasks,
    List<ReportEntity> reports,
  ) {
    final activities = <ActivityItem>[];

    // Convert maintenance tasks to activities
    activities.addAll(maintenanceTasks.map((task) => ActivityItem(
          id: task.id,
          type: ActivityType.maintenance,
          title: task.title,
          description: task.description,
          status: task.status,
          date: task.scheduledDate ?? task.createdAt,
          machineName: task.machineName,
          technicianName: task.technicianName,
        )));

    // Convert reports to activities
    activities.addAll(reports.map((report) => ActivityItem(
          id: report.id,
          type: ActivityType.report,
          title: report.title,
          description: report.description,
          status: report.status,
          date: report.completedAt ?? report.createdAt,
          machineName: report.machineName,
          technicianName: report.technicianName,
        )));

    // Sort by date (newest first)
    activities.sort((a, b) => b.date.compareTo(a.date));

    return activities;
  }

  Widget _buildActivitiesList(List<ActivityItem> activities) {
    return Column(
      children: activities.map((activity) => _buildActivityItem(activity)).toList(),
    );
  }

  Widget _buildActivityItem(ActivityItem activity) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: AppTheme.borderRadiusMedium,
        border: Border.all(color: AppColors.gray200),
        boxShadow: AppTheme.shadowSmall,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildActivityIcon(activity.type),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activity.title,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (activity.description != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    activity.description!,
                    style: AppTextStyles.bodySmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildStatusBadge(activity.status),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _formatDate(activity.date),
                        style: AppTextStyles.labelSmall.copyWith(
                          color: AppColors.gray600,
                        ),
                      ),
                    ),
                  ],
                ),
                if (activity.machineName != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Machine: ${activity.machineName!}',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: AppColors.gray600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityIcon(ActivityType type) {
    final icon = type == ActivityType.maintenance
        ? Icons.construction
        : Icons.assignment;

    final color = type == ActivityType.maintenance
        ? AppColors.warning
        : AppColors.info;

    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 20, color: color),
    );
  }

  Widget _buildStatusBadge(String status) {
    final statusColor = _getStatusColor(status);
    final statusText = _getStatusText(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        borderRadius: AppTheme.borderRadiusSmall,
        border: Border.all(color: statusColor.withOpacity(0.3)),
      ),
      child: Text(
        statusText,
        style: AppTextStyles.labelSmall.copyWith(
          color: statusColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
      case 'approved':
        return AppColors.success;
      case 'in_progress':
      case 'submitted':
        return AppColors.info;
      case 'pending':
        return AppColors.warning;
      case 'cancelled':
      case 'rejected':
        return AppColors.error;
      default:
        return AppColors.gray500;
    }
  }

  String _getStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return 'Terminé';
      case 'in_progress':
        return 'En cours';
      case 'pending':
        return 'En attente';
      case 'cancelled':
        return 'Annulé';
      case 'submitted':
        return 'Soumis';
      case 'approved':
        return 'Approuvé';
      case 'rejected':
        return 'Rejeté';
      default:
        return status;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        if (difference.inMinutes == 0) {
          return 'À l\'instant';
        }
        return 'Il y a ${difference.inMinutes} min';
      }
      return 'Il y a ${difference.inHours} h';
    } else if (difference.inDays == 1) {
      return 'Hier à ${DateFormat('HH:mm').format(date)}';
    } else if (difference.inDays < 7) {
      return DateFormat('EEE à HH:mm').format(date);
    } else {
      return DateFormat('dd/MM/yyyy à HH:mm').format(date);
    }
  }

  Widget _buildLoadingState() {
    return Column(
      children: List.generate(3, (index) => _buildSkeletonItem()),
    );
  }

  Widget _buildSkeletonItem() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: AppTheme.borderRadiusMedium,
        border: Border.all(color: AppColors.gray200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.gray200,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  height: 16,
                  decoration: BoxDecoration(
                    color: AppColors.gray200,
                    borderRadius: AppTheme.borderRadiusSmall,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  height: 12,
                  decoration: BoxDecoration(
                    color: AppColors.gray200,
                    borderRadius: AppTheme.borderRadiusSmall,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: 80,
                  height: 20,
                  decoration: BoxDecoration(
                    color: AppColors.gray200,
                    borderRadius: AppTheme.borderRadiusSmall,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.gray100,
        borderRadius: AppTheme.borderRadiusMedium,
      ),
      child: Column(
        children: [
          Icon(
            Icons.history,
            size: 48,
            color: AppColors.gray400,
          ),
          const SizedBox(height: 12),
          Text(
            'Aucune activité récente',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.gray600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Les activités apparaîtront ici',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.gray500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.error.withOpacity(0.1),
        borderRadius: AppTheme.borderRadiusMedium,
        border: Border.all(color: AppColors.error.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: AppColors.error, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Erreur lors du chargement des activités',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.error,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ActivityItem {
  final String id;
  final ActivityType type;
  final String title;
  final String? description;
  final String status;
  final DateTime date;
  final String? machineName;
  final String? technicianName;

  ActivityItem({
    required this.id,
    required this.type,
    required this.title,
    this.description,
    required this.status,
    required this.date,
    this.machineName,
    this.technicianName,
  });
}

enum ActivityType {
  maintenance,
  report,
}
