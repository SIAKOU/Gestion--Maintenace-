// lib/presentation/pages/maintenance/maintenance_calendar_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:maintenance_pro/domain/entities/maintenance_entity.dart';
import 'package:maintenance_pro/presentation/blocs/maintenance/maintenance_bloc.dart';
import 'package:maintenance_pro/presentation/blocs/maintenance/maintenance_event.dart';
import 'package:maintenance_pro/presentation/blocs/maintenance/maintenance_state.dart';
import 'package:maintenance_pro/presentation/widgets/common/app_appbar.dart';
import 'package:maintenance_pro/presentation/widgets/common/error_widget.dart';
import 'package:maintenance_pro/presentation/widgets/common/loading_indicator.dart';
import 'package:maintenance_pro/theme/app_theme.dart';
import 'package:maintenance_pro/theme/colors.dart';
import 'package:maintenance_pro/theme/text_styles.dart';

class MaintenanceCalendarPage extends StatefulWidget {
  const MaintenanceCalendarPage({super.key});

  @override
  State<MaintenanceCalendarPage> createState() => _MaintenanceCalendarPageState();
}

class _MaintenanceCalendarPageState extends State<MaintenanceCalendarPage> {
  late final Map<DateTime, List<MaintenanceEntity>> _events;
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _events = {};
    _selectedDay = _focusedDay;
    
    // Charger les maintenances
    context.read<MaintenanceBloc>().add(LoadMaintenanceTasks());
  }

  Map<DateTime, List<MaintenanceEntity>> _groupMaintenanceByDate(
      List<MaintenanceEntity> maintenanceTasks) {
    final grouped = <DateTime, List<MaintenanceEntity>>{};
    
    for (final maintenance in maintenanceTasks) {
      if (maintenance.scheduledDate != null) {
        final date = DateTime(
          maintenance.scheduledDate!.year,
          maintenance.scheduledDate!.month,
          maintenance.scheduledDate!.day,
        );
        
        if (grouped.containsKey(date)) {
          grouped[date]!.add(maintenance);
        } else {
          grouped[date] = [maintenance];
        }
      }
    }
    
    return grouped;
  }

  List<MaintenanceEntity> _getEventsForDay(DateTime day) {
    return _events[day] ?? [];
  }

  void _onDaySelected(DateTime selectedDay, DateTime focusedDay) {
    setState(() {
      _selectedDay = selectedDay;
      _focusedDay = focusedDay;
    });
  }

  void _onFormatChanged(CalendarFormat format) {
    setState(() {
      _calendarFormat = format;
    });
  }

  void _onPageChanged(DateTime focusedDay) {
    setState(() {
      _focusedDay = focusedDay;
    });
  }

  void _navigateToMaintenanceDetail(String maintenanceId) {
    Navigator.pushNamed(
      context,
      '/maintenance/detail',
      arguments: maintenanceId,
    );
  }

  void _navigateToMaintenanceForm() {
    Navigator.pushNamed(context, '/maintenance/form');
  }

  Color _getEventColor(String status) {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppAppBar(
        title: 'Calendrier Maintenance',
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _navigateToMaintenanceForm,
            tooltip: 'Nouvelle maintenance',
          ),
        ],
      ),
      body: BlocConsumer<MaintenanceBloc, MaintenanceState>(
        listener: (context, state) {
          if (state is MaintenanceError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          } else if (state is MaintenanceLoaded) {
            setState(() {
              _events = _groupMaintenanceByDate(state.maintenanceTasks);
            });
          }
        },
        builder: (context, state) {
          if (state is MaintenanceLoading) {
            return const PageLoading(message: 'Chargement du calendrier...');
          } else if (state is MaintenanceError) {
            return AppErrorWidget(
              message: state.message,
              onRetry: () => context.read<MaintenanceBloc>().add(LoadMaintenanceTasks()),
            );
          }

          return Column(
            children: [
              // Calendrier
              _buildCalendar(),
              // Événements du jour sélectionné
              Expanded(
                child: _buildEventList(),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCalendar() {
    return Card(
      margin: AppTheme.paddingMedium,
      child: TableCalendar<MaintenanceEntity>(
        firstDay: DateTime.now().subtract(const Duration(days: 365)),
        lastDay: DateTime.now().add(const Duration(days: 365)),
        focusedDay: _focusedDay,
        selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
        calendarFormat: _calendarFormat,
        eventLoader: _getEventsForDay,
        startingDayOfWeek: StartingDayOfWeek.monday,
        calendarStyle: CalendarStyle(
          todayDecoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          selectedDecoration: BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
          ),
          markerDecoration: BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
          ),
          markerSize: 6,
          outsideDaysVisible: false,
        ),
        headerStyle: HeaderStyle(
          formatButtonVisible: true,
          titleCentered: true,
          formatButtonShowsNext: false,
          formatButtonDecoration: BoxDecoration(
            border: Border.all(color: AppColors.primary),
            borderRadius: AppTheme.borderRadiusSmall,
          ),
          formatButtonTextStyle: AppTextStyles.buttonSmall.copyWith(
            color: AppColors.primary,
          ),
        ),
        onDaySelected: _onDaySelected,
        onFormatChanged: _onFormatChanged,
        onPageChanged: _onPageChanged,
      ),
    );
  }

  Widget _buildEventList() {
    final events = _selectedDay != null ? _getEventsForDay(_selectedDay!) : [];

    if (events.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.event_available,
              size: 64,
              color: AppColors.gray400,
            ),
            const SizedBox(height: 16),
            Text(
              'Aucune maintenance programmée',
              style: AppTextStyles.titleMedium.copyWith(
                color: AppColors.gray600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Sélectionnez une autre date ou créez une nouvelle maintenance',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.gray500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: AppTheme.paddingMedium,
      itemCount: events.length,
      itemBuilder: (context, index) {
        final maintenance = events[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: _getEventColor(maintenance.status),
                shape: BoxShape.circle,
              ),
            ),
            title: Text(
              maintenance.title,
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (maintenance.machineName != null)
                  Text(
                    maintenance.machineName!,
                    style: AppTextStyles.bodySmall,
                  ),
                Text(
                  '${maintenance.scheduledDate?.hour.toString().padLeft(2, '0')}:${maintenance.scheduledDate?.minute.toString().padLeft(2, '0')}',
                  style: AppTextStyles.labelSmall.copyWith(
                    color: AppColors.gray600,
                  ),
                ),
              ],
            ),
            trailing: Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: AppColors.gray500,
            ),
            onTap: () => _navigateToMaintenanceDetail(maintenance.id),
          ),
        );
      },
    );
  }
}
