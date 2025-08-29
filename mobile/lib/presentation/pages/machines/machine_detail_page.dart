// lib/presentation/pages/machines/machine_detail_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:maintenance_pro/domain/entities/machine_entity.dart';
import 'package:maintenance_pro/presentation/blocs/machine/machine_bloc.dart';
import 'package:maintenance_pro/presentation/blocs/machine/machine_event.dart';
import 'package:maintenance_pro/presentation/blocs/machine/machine_state.dart';
import 'package:maintenance_pro/presentation/widgets/common/app_appbar.dart';
import 'package:maintenance_pro/presentation/widgets/common/error_widget.dart';
import 'package:maintenance_pro/presentation/widgets/common/loading_indicator.dart';
import 'package:maintenance_pro/theme/app_theme.dart';
import 'package:maintenance_pro/theme/colors.dart';
import 'package:maintenance_pro/theme/text_styles.dart';
import 'package:url_launcher/url_launcher.dart';

class MachineDetailPage extends StatefulWidget {
  final String machineId;

  const MachineDetailPage({super.key, required this.machineId});

  @override
  State<MachineDetailPage> createState() => _MachineDetailPageState();
}

class _MachineDetailPageState extends State<MachineDetailPage> {
  @override
  void initState() {
    super.initState();
    _loadMachineDetail();
  }

  void _loadMachineDetail() {
    context.read<MachineBloc>().add(LoadMachineDetail(widget.machineId));
  }

  void _navigateToEditMachine(MachineEntity machine) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MachineFormPage(machine: machine),
      ),
    ).then((_) => _loadMachineDetail());
  }

  void _updateMachineStatus(String newStatus) {
    context.read<MachineBloc>().add(UpdateMachineStatus(
          machineId: widget.machineId,
          status: newStatus,
        ));
  }

  void _showStatusDialog(MachineEntity machine) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Modifier le statut'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildStatusOption('operational', 'Opérationnel', machine.status),
              _buildStatusOption('maintenance', 'En maintenance', machine.status),
              _buildStatusOption('breakdown', 'En panne', machine.status),
              _buildStatusOption('retired', 'Retiré', machine.status),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatusOption(String value, String label, String currentStatus) {
    return ListTile(
      leading: Icon(
        Icons.circle,
        size: 12,
        color: AppColors.getMachineStatusColor(value),
      ),
      title: Text(label),
      trailing: currentStatus == value
          ? const Icon(Icons.check, color: AppColors.primary)
          : null,
      onTap: () {
        Navigator.pop(context);
        _updateMachineStatus(value);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppAppBar(
        title: 'Détails de la machine',
        showBackButton: true,
      ),
      body: BlocConsumer<MachineBloc, MachineState>(
        listener: (context, state) {
          if (state is MachineError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          } else if (state is MachineStatusUpdated) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Statut mis à jour avec succès')),
            );
            _loadMachineDetail();
          }
        },
        builder: (context, state) {
          if (state is MachineDetailLoading) {
            return const PageLoading(message: 'Chargement des détails...');
          } else if (state is MachineDetailError) {
            return AppErrorWidget(
              message: state.message,
              onRetry: _loadMachineDetail,
            );
          } else if (state is MachineDetailLoaded) {
            return _buildMachineDetail(state.machine);
          }
          return const SizedBox();
        },
      ),
    );
  }

  Widget _buildMachineDetail(MachineEntity machine) {
    return SingleChildScrollView(
      padding: AppTheme.paddingMedium,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête avec image et statut
          _buildMachineHeader(machine),
          const SizedBox(height: 24),
          // Informations générales
          _buildSectionTitle('Informations générales'),
          const SizedBox(height: 16),
          _buildInfoGrid(machine),
          const SizedBox(height: 24),
          // Maintenance
          _buildMaintenanceSection(machine),
          const SizedBox(height: 24),
          // Historique de maintenance
          if (machine.maintenanceHistory.isNotEmpty) ...[
            _buildSectionTitle('Historique de maintenance'),
            const SizedBox(height: 16),
            _buildMaintenanceHistory(machine),
          ],
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildMachineHeader(MachineEntity machine) {
    final statusColor = AppColors.getMachineStatusColor(machine.status);
    final statusText = _getStatusText(machine.status);

    return Row(
      children: [
        // Image de la machine
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: AppColors.gray200,
            borderRadius: AppTheme.borderRadiusLarge,
            image: machine.imageUrl != null
                ? DecorationImage(
                    image: NetworkImage(machine.imageUrl!),
                    fit: BoxFit.cover,
                  )
                : null,
          ),
          child: machine.imageUrl == null
              ? Icon(
                  Icons.build,
                  size: 40,
                  color: AppColors.gray500,
                )
              : null,
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                machine.name,
                style: AppTextStyles.titleLarge.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                machine.reference,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.gray600,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: statusColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    statusText,
                    style: AppTextStyles.labelMedium.copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(Icons.edit),
          onPressed: () => _navigateToEditMachine(machine),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: AppTextStyles.titleMedium.copyWith(
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildInfoGrid(MachineEntity machine) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 3,
      crossAxisSpacing: 16,
      mainAxisSpacing: 12,
      children: [
        _buildInfoItem('Localisation', machine.location, Icons.location_on),
        if (machine.manufacturer != null)
          _buildInfoItem('Fabricant', machine.manufacturer!, Icons.business),
        if (machine.model != null)
          _buildInfoItem('Modèle', machine.model!, Icons.model_training),
        if (machine.serialNumber != null)
          _buildInfoItem('N° de série', machine.serialNumber!, Icons.confirmation_number),
        if (machine.installationDate != null)
          _buildInfoItem(
            'Installation',
            DateFormat('dd/MM/yyyy').format(machine.installationDate!),
            Icons.calendar_today,
          ),
        _buildInfoItem('Description', machine.description, Icons.description),
      ],
    );
  }

  Widget _buildInfoItem(String label, String value, IconData icon) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 16,
          color: AppColors.gray500,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyles.labelSmall.copyWith(
                  color: AppColors.gray500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: AppTextStyles.bodySmall.copyWith(
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMaintenanceSection(MachineEntity machine) {
    final daysUntilMaintenance = machine.nextMaintenanceDate != null
        ? machine.nextMaintenanceDate!.difference(DateTime.now()).inDays
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Maintenance'),
        const SizedBox(height: 16),
        if (machine.lastMaintenanceDate != null)
          _buildMaintenanceItem(
            'Dernière maintenance',
            DateFormat('dd/MM/yyyy').format(machine.lastMaintenanceDate!),
            Icons.history,
          ),
        if (machine.nextMaintenanceDate != null)
          _buildMaintenanceItem(
            'Prochaine maintenance',
            DateFormat('dd/MM/yyyy').format(machine.nextMaintenanceDate!),
            Icons.calendar_today,
            isUrgent: daysUntilMaintenance! <= 7,
          ),
        if (machine.maintenanceIntervalDays != null)
          _buildMaintenanceItem(
            'Intervalle',
            '${machine.maintenanceIntervalDays} jours',
            Icons.timer,
          ),
        if (machine.nextMaintenanceDate == null &&
            machine.maintenanceIntervalDays == null)
          Text(
            'Aucune maintenance programmée',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.gray500,
            ),
          ),
      ],
    );
  }

  Widget _buildMaintenanceItem(String label, String value, IconData icon,
      {bool isUrgent = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isUrgent ? AppColors.warning.withOpacity(0.1) : AppColors.gray100,
        borderRadius: AppTheme.borderRadiusMedium,
        border: Border.all(
          color: isUrgent ? AppColors.warning : AppColors.gray300,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 20,
            color: isUrgent ? AppColors.warning : AppColors.gray600,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTextStyles.labelSmall.copyWith(
                    color: AppColors.gray600,
                  ),
                ),
                Text(
                  value,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: isUrgent ? AppColors.warning : AppColors.onSurface,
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

  Widget _buildMaintenanceHistory(MachineEntity machine) {
    return Column(
      children: machine.maintenanceHistory
          .take(5)
          .map((maintenance) => _buildMaintenanceHistoryItem(maintenance))
          .toList(),
    );
  }

  Widget _buildMaintenanceHistoryItem(MaintenanceTaskEntity maintenance) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.gray100,
        borderRadius: AppTheme.borderRadiusMedium,
      ),
      child: Row(
        children: [
          Icon(
            Icons.construction,
            size: 16,
            color: AppColors.gray500,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  maintenance.type,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${DateFormat('dd/MM/yyyy').format(maintenance.date)} - ${maintenance.technician}',
                  style: AppTextStyles.labelSmall.copyWith(
                    color: AppColors.gray600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'operational':
        return 'Opérationnel';
      case 'maintenance':
        return 'En maintenance';
      case 'breakdown':
        return 'En panne';
      case 'retired':
        return 'Retiré';
      default:
        return status;
    }
  }
}
