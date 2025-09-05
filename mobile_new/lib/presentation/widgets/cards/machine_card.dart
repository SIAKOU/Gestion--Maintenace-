// lib/presentation/widgets/cards/machine_card.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../domain/entities/machine_entity.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/colors.dart';
import '../../../theme/text_styles.dart';

class MachineCard extends StatelessWidget {
  final MachineEntity machine;
  final VoidCallback? onTap;
  final bool showStatus;
  final bool showNextMaintenance;

  const MachineCard({
    super.key,
    required this.machine,
    this.onTap,
    this.showStatus = true,
    this.showNextMaintenance = true,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = AppColors.getMachineStatusColor(machine.status);
    final daysUntilMaintenance = machine.nextMaintenanceDate?.difference(DateTime.now()).inDays;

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
              Row(
                children: [
                  // Image de la machine
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: AppColors.gray200,
                      borderRadius: AppTheme.borderRadiusMedium,
                      image: machine.imageUrl != null
                          ? DecorationImage(
                              image: CachedNetworkImageProvider(machine.imageUrl!),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: machine.imageUrl == null
                        ? const Icon(
                            Icons.build,
                            size: 30,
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
                          style: AppTextStyles.titleMedium.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          machine.reference,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.gray600,
                          ),
                        ),
                        if (showStatus)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Row(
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
                                  _getStatusText(machine.status),
                                  style: AppTextStyles.labelSmall.copyWith(
                                    color: statusColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Informations supplémentaires
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  _InfoChip(
                    icon: Icons.location_on,
                    text: machine.location,
                  ),
                  if (machine.manufacturer != null)
                    _InfoChip(
                      icon: Icons.business,
                      text: machine.manufacturer!,
                    ),
                  if (showNextMaintenance && machine.nextMaintenanceDate != null)
                    _InfoChip(
                      icon: Icons.calendar_today,
                    text: 'Maintenance: ${DateFormat('dd/MM/yyyy').format(machine.nextMaintenanceDate!)}',
                      color: (daysUntilMaintenance != null && daysUntilMaintenance <= 7) ? AppColors.warning : null,
                    ),
                ],
              ),
            ],
          ),
        ),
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
