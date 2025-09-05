// lib/presentation/widgets/dashboard/recent_activities.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../theme/app_theme.dart';
import '../../../theme/colors.dart';
import '../../../theme/text_styles.dart';
import '../../blocs/maintenance/maintenance_bloc.dart';
import '../../blocs/report/report_bloc.dart';

class RecentActivities extends StatefulWidget {
  final int maxItems;
  final VoidCallback? onViewMore;

  const RecentActivities({
    super.key,
    this.maxItems = 10,
    this.onViewMore,
  });

  @override
  State<RecentActivities> createState() => _RecentActivitiesState();
}

class _RecentActivitiesState extends State<RecentActivities> {
  @override
  void initState() {
    super.initState();
    _loadRecentActivities();
  }

  void _loadRecentActivities() {
    // Charger les maintenances récentes
    context.read<MaintenanceBloc>().add(
      LoadMaintenanceSchedules(
        page: 1,
        limit: widget.maxItems,
      ),
    );
    
    // Charger les rapports récents
    context.read<ReportBloc>().add(
      LoadReports(
        page: 1,
        limit: widget.maxItems,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.history,
                  color: AppColors.primary,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  'Activités récentes',
                  style: AppTextStyles.titleMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                if (widget.onViewMore != null)
                  TextButton(
                    onPressed: widget.onViewMore,
                    child: Text(
                      'Voir tout',
                      style: AppTextStyles.labelMedium.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            _buildActivitiesList(),
          ],
        ),
      ),
    );
  }

  Widget _buildActivitiesList() {
    return BlocBuilder<MaintenanceBloc, MaintenanceState>(
      builder: (context, maintenanceState) {
        return BlocBuilder<ReportBloc, ReportState>(
          builder: (context, reportState) {
            final activities = _combineActivities(maintenanceState, reportState);
            
            if (activities.isEmpty) {
              return _buildEmptyState();
            }

            return Column(
              children: activities.take(widget.maxItems).map((activity) {
                return _buildActivityItem(activity);
              }).toList(),
            );
          },
        );
      },
    );
  }

  List<ActivityItem> _combineActivities(MaintenanceState maintenanceState, ReportState reportState) {
    final activities = <ActivityItem>[];

    // Ajouter les maintenances
    if (maintenanceState is MaintenanceSchedulesLoaded) {
      for (final maintenance in maintenanceState.schedules) {
        activities.add(ActivityItem(
          type: ActivityType.maintenance,
          title: maintenance.title,
          subtitle: maintenance.machineId,
          date: maintenance.scheduledDate,
          status: maintenance.status,
          icon: Icons.build_circle,
          color: _getMaintenanceColor(maintenance.status),
          data: maintenance,
        ));
      }
    }

    // Ajouter les rapports
    if (reportState is ReportLoaded) {
      for (final report in reportState.reports) {
        activities.add(ActivityItem(
          type: ActivityType.report,
          title: report.title,
          subtitle: report.machineName ?? 'Machine inconnue',
          date: report.completedAt ?? report.createdAt,
          status: report.status,
          icon: Icons.assignment,
          color: _getReportColor(report.status),
          data: report,
        ));
      }
    }

    // Trier par date (plus récent d'abord)
    activities.sort((a, b) => b.date.compareTo(a.date));

    return activities;
  }

  Color _getMaintenanceColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return AppColors.warning;
      case 'in_progress':
        return AppColors.info;
      case 'completed':
        return AppColors.success;
      case 'cancelled':
        return AppColors.error;
      default:
        return AppColors.gray500;
    }
  }

  Color _getReportColor(String status) {
    switch (status.toLowerCase()) {
      case 'draft':
        return AppColors.gray600;
      case 'submitted':
        return AppColors.info;
      case 'approved':
        return AppColors.success;
      case 'rejected':
        return AppColors.error;
      default:
        return AppColors.gray500;
    }
  }

  Widget _buildActivityItem(ActivityItem activity) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.gray50,
        borderRadius: AppTheme.borderRadiusSmall,
        border: Border.all(
          color: AppColors.gray200,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: activity.color.withValues(alpha: 0.1),
              borderRadius: AppTheme.borderRadiusSmall,
            ),
            child: Icon(
              activity.icon,
              size: 20,
              color: activity.color,
            ),
          ),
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
                const SizedBox(height: 2),
                Text(
                  activity.subtitle,
                  style: AppTextStyles.labelSmall.copyWith(
                    color: AppColors.gray600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: activity.color.withValues(alpha: 0.1),
                        borderRadius: AppTheme.borderRadiusSmall,
                        border: Border.all(
                          color: activity.color.withValues(alpha: 0.3),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        _getStatusText(activity.type, activity.status),
                        style: AppTextStyles.labelSmall.copyWith(
                          color: activity.color,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      _formatDate(activity.date),
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.gray500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getStatusText(ActivityType type, String status) {
    if (type == ActivityType.maintenance) {
      switch (status.toLowerCase()) {
        case 'pending':
          return 'En attente';
        case 'in_progress':
          return 'En cours';
        case 'completed':
          return 'Terminée';
        case 'cancelled':
          return 'Annulée';
        default:
          return status;
      }
    } else {
      switch (status.toLowerCase()) {
        case 'draft':
          return 'Brouillon';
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
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        if (difference.inMinutes == 0) {
          return "À l'instant";
        }
        return "Il y a ${difference.inMinutes}min";
      }
      return "Il y a ${difference.inHours}h";
    } else if (difference.inDays == 1) {
      return "Hier";
    } else if (difference.inDays < 7) {
      return "Il y a ${difference.inDays} jours";
    } else {
      return DateFormat('dd/MM/yyyy').format(date);
    }
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          const Icon(
            Icons.history,
            size: 48,
            color: AppColors.gray400,
          ),
          const SizedBox(height: 16),
          Text(
            'Aucune activité récente',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.gray600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Les activités apparaîtront ici une fois créées',
            style: AppTextStyles.labelSmall.copyWith(
              color: AppColors.gray500,
            ),
          ),
        ],
      ),
    );
  }
}

// Classes utilitaires
enum ActivityType {
  maintenance,
  report,
}

class ActivityItem {
  final ActivityType type;
  final String title;
  final String subtitle;
  final DateTime date;
  final String status;
  final IconData icon;
  final Color color;
  final dynamic data;

  ActivityItem({
    required this.type,
    required this.title,
    required this.subtitle,
    required this.date,
    required this.status,
    required this.icon,
    required this.color,
    this.data,
  });
}
