// lib/presentation/pages/dashboard/dashboard_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:maintenance_pro/domain/entities/machine_entity.dart';
import 'package:maintenance_pro/domain/entities/maintenance_entity.dart';
import 'package:maintenance_pro/domain/entities/report_entity.dart';
import 'package:maintenance_pro/presentation/blocs/machine/machine_bloc.dart';
import 'package:maintenance_pro/presentation/blocs/maintenance/maintenance_bloc.dart';
import 'package:maintenance_pro/presentation/blocs/report/report_bloc.dart';
import 'package:maintenance_pro/presentation/widgets/common/app_appbar.dart';
import 'package:maintenance_pro/presentation/widgets/common/loading_indicator.dart';
import 'package:maintenance_pro/presentation/widgets/dashboard/recent_activities.dart';
import 'package:maintenance_pro/presentation/widgets/dashboard/stats_card.dart';
import 'package:maintenance_pro/theme/app_theme.dart';
import 'package:maintenance_pro/theme/colors.dart';
import 'package:maintenance_pro/theme/text_styles.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final RefreshController _refreshController = RefreshController();
  int _operationalMachines = 0;
  int _totalMachines = 0;
  int _pendingMaintenance = 0;
  int _completedReports = 0;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  void _loadDashboardData() {
    context.read<MachineBloc>().add(LoadMachines());
    context.read<MaintenanceBloc>().add(LoadMaintenanceTasks());
    context.read<ReportBloc>().add(LoadReports());
  }

  Future<void> _onRefresh() async {
    _loadDashboardData();
    await Future.delayed(const Duration(milliseconds: 1000));
    _refreshController.refreshCompleted();
  }

  void _calculateStats(List<MachineEntity> machines, 
                      List<MaintenanceEntity> maintenanceTasks,
                      List<ReportEntity> reports) {
    setState(() {
      _totalMachines = machines.length;
      _operationalMachines = machines
          .where((machine) => machine.status.toLowerCase() == 'operational')
          .length;
      
      _pendingMaintenance = maintenanceTasks
          .where((task) => task.status.toLowerCase() == 'pending')
          .length;
      
      _completedReports = reports
          .where((report) => report.status.toLowerCase() == 'completed')
          .length;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppAppBar(
        title: 'Tableau de bord',
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => _showNotifications(),
          ),
        ],
      ),
      body: MultiBlocListener(
        listeners: [
          BlocListener<MachineBloc, MachineState>(
            listener: (context, state) {
              if (state is MachineError) {
                _showErrorSnackbar(state.message);
              }
            },
          ),
          BlocListener<MaintenanceBloc, MaintenanceState>(
            listener: (context, state) {
              if (state is MaintenanceError) {
                _showErrorSnackbar(state.message);
              }
            },
          ),
          BlocListener<ReportBloc, ReportState>(
            listener: (context, state) {
              if (state is ReportError) {
                _showErrorSnackbar(state.message);
              }
            },
          ),
        ],
        child: SmartRefresher(
          controller: _refreshController,
          onRefresh: _onRefresh,
          header: const ClassicHeader(
            completeText: 'Actualisation terminée',
            refreshingText: 'Mise à jour...',
            releaseText: 'Relâchez pour actualiser',
            idleText: 'Tirez pour actualiser',
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildWelcomeHeader(),
                const SizedBox(height: 24),
                _buildStatsSection(),
                const SizedBox(height: 24),
                _buildQuickActions(),
                const SizedBox(height: 24),
                _buildRecentActivitiesSection(),
                const SizedBox(height: 24),
                _buildMachineHealthSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeHeader() {
    return BlocBuilder<MachineBloc, MachineState>(
      builder: (context, machineState) {
        return BlocBuilder<MaintenanceBloc, MaintenanceState>(
          builder: (context, maintenanceState) {
            return BlocBuilder<ReportBloc, ReportState>(
              builder: (context, reportState) {
                if (machineState is MachineLoaded &&
                    maintenanceState is MaintenanceLoaded &&
                    reportState is ReportLoaded) {
                  _calculateStats(
                    machineState.machines,
                    maintenanceState.maintenanceTasks,
                    reportState.reports,
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bonjour,',
                      style: AppTextStyles.titleLarge.copyWith(
                        color: AppColors.gray600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Bienvenue sur MaintenancePro',
                      style: AppTextStyles.headlineSmall.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.onBackground,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Gérez votre parc machine en toute simplicité',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.gray600,
                      ),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildStatsSection() {
    return BlocBuilder<MachineBloc, MachineState>(
      builder: (context, machineState) {
        return BlocBuilder<MaintenanceBloc, MaintenanceState>(
          builder: (context, maintenanceState) {
            return BlocBuilder<ReportBloc, ReportState>(
              builder: (context, reportState) {
                if (machineState is MachineLoading ||
                    maintenanceState is MaintenanceLoading ||
                    reportState is ReportLoading) {
                  return const Center(child: LoadingIndicator());
                }

                final efficiency = _totalMachines > 0
                    ? ((_operationalMachines / _totalMachines) * 100).round()
                    : 0;

                return GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.85,
                  children: [
                    StatsCard(
                      title: 'Efficacité',
                      value: '$efficiency%',
                      icon: Icons.trending_up,
                      color: efficiency >= 80
                          ? AppColors.success
                          : efficiency >= 60
                              ? AppColors.warning
                              : AppColors.error,
                      trend: efficiency >= 80 ? '↑' : efficiency >= 60 ? '→' : '↓',
                    ),
                    StatsCard(
                      title: 'Machines',
                      value: '$_operationalMachines/$_totalMachines',
                      icon: Icons.build,
                      color: _operationalMachines == _totalMachines
                          ? AppColors.success
                          : AppColors.warning,
                    ),
                    StatsCard(
                      title: 'Maintenance',
                      value: _pendingMaintenance.toString(),
                      icon: Icons.construction,
                      color: _pendingMaintenance > 0
                          ? AppColors.warning
                          : AppColors.success,
                    ),
                    StatsCard(
                      title: 'Rapports',
                      value: _completedReports.toString(),
                      icon: Icons.assignment,
                      color: AppColors.info,
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Actions rapides',
          style: AppTextStyles.titleMedium.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.9,
          children: [
            _buildActionButton(
              icon: Icons.add,
              label: 'Nouveau rapport',
              onTap: () => _navigateToReportForm(),
              color: AppColors.primary,
            ),
            _buildActionButton(
              icon: Icons.build,
              label: 'Machines',
              onTap: () => _navigateToMachines(),
              color: AppColors.secondary,
            ),
            _buildActionButton(
              icon: Icons.calendar_today,
              label: 'Calendrier',
              onTap: () => _navigateToCalendar(),
              color: AppColors.info,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required Color color,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: AppTheme.borderRadiusMedium,
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 24, color: color),
            const SizedBox(height: 8),
            Text(
              label,
              style: AppTextStyles.labelMedium.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivitiesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Activités récentes',
              style: AppTextStyles.titleMedium.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            TextButton(
              onPressed: () => _navigateToActivities(),
              child: Text(
                'Voir tout',
                style: AppTextStyles.labelMedium.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const RecentActivities(limit: 5),
      ],
    );
  }

  Widget _buildMachineHealthSection() {
    return BlocBuilder<MachineBloc, MachineState>(
      builder: (context, state) {
        if (state is MachineLoading) {
          return const Center(child: LoadingIndicator());
        }

        if (state is MachineLoaded) {
          final machinesNeedingAttention = state.machines.where((machine) {
            return machine.status.toLowerCase() != 'operational' ||
                (machine.nextMaintenanceDate != null &&
                    machine.nextMaintenanceDate!
                        .difference(DateTime.now())
                        .inDays <= 7);
          }).toList();

          if (machinesNeedingAttention.isEmpty) {
            return Container();
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Machines nécessitant attention',
                style: AppTextStyles.titleMedium.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              ...machinesNeedingAttention.take(3).map((machine) {
                return _buildMachineAlertItem(machine);
              }),
            ],
          );
        }

        return Container();
      },
    );
  }

  Widget _buildMachineAlertItem(MachineEntity machine) {
    final isMaintenanceDue = machine.nextMaintenanceDate != null &&
        machine.nextMaintenanceDate!.difference(DateTime.now()).inDays <= 7;
    final isBroken = machine.status.toLowerCase() == 'breakdown';

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isBroken
            ? AppColors.error.withOpacity(0.1)
            : AppColors.warning.withOpacity(0.1),
        borderRadius: AppTheme.borderRadiusMedium,
        border: Border.all(
          color: isBroken
              ? AppColors.error.withOpacity(0.3)
              : AppColors.warning.withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            isBroken ? Icons.error_outline : Icons.warning_amber,
            color: isBroken ? AppColors.error : AppColors.warning,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  machine.name,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isBroken
                      ? 'En panne - Intervention nécessaire'
                      : 'Maintenance prévue bientôt',
                  style: AppTextStyles.bodySmall,
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.arrow_forward_ios, size: 16),
            onPressed: () => _navigateToMachineDetail(machine.id),
          ),
        ],
      ),
    );
  }

  void _showNotifications() {
    // TODO: Implémenter la page des notifications
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Notifications - À implémenter')),
    );
  }

  void _navigateToReportForm() {
    Navigator.pushNamed(context, '/report-form');
  }

  void _navigateToMachines() {
    Navigator.pushNamed(context, '/machines');
  }

  void _navigateToCalendar() {
    Navigator.pushNamed(context, '/calendar');
  }

  void _navigateToActivities() {
    Navigator.pushNamed(context, '/activities');
  }

  void _navigateToMachineDetail(String machineId) {
    Navigator.pushNamed(
      context,
      '/machine-detail',
      arguments: machineId,
    );
  }

  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
      ),
    );
  }
}
