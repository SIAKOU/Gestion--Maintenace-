// lib/presentation/pages/maintenance/maintenance_list_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:maintenance_pro/domain/entities/maintenance_entity.dart';
import 'package:maintenance_pro/presentation/blocs/maintenance/maintenance_bloc.dart';
import 'package:maintenance_pro/presentation/blocs/maintenance/maintenance_event.dart';
import 'package:maintenance_pro/presentation/blocs/maintenance/maintenance_state.dart';
import 'package:maintenance_pro/presentation/widgets/cards/maintenance_card.dart';
import 'package:maintenance_pro/presentation/widgets/common/app_appbar.dart';
import 'package:maintenance_pro/presentation/widgets/common/error_widget.dart';
import 'package:maintenance_pro/presentation/widgets/common/loading_indicator.dart';
import 'package:maintenance_pro/theme/app_theme.dart';
import 'package:maintenance_pro/theme/colors.dart';
import 'package:maintenance_pro/theme/text_styles.dart';

class MaintenanceListPage extends StatefulWidget {
  final String? filterStatus;
  final String? machineId;

  const MaintenanceListPage({
    super.key,
    this.filterStatus,
    this.machineId,
  });

  @override
  State<MaintenanceListPage> createState() => _MaintenanceListPageState();
}

class _MaintenanceListPageState extends State<MaintenanceListPage> {
  final _scrollController = ScrollController();
  String _selectedFilter = 'all';
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _selectedFilter = widget.filterStatus ?? 'all';
    
    // Charger les données initiales
    _loadMaintenanceTasks();
    
    // Configurer le scroll controller pour le chargement infini
    _scrollController.addListener(_onScroll);
  }

  void _loadMaintenanceTasks() {
    context.read<MaintenanceBloc>().add(LoadMaintenanceTasks(
          status: _selectedFilter == 'all' ? null : _selectedFilter,
          machineId: widget.machineId,
          searchQuery: _searchQuery.isNotEmpty ? _searchQuery : null,
        ));
  }

  void _onScroll() {
    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      context.read<MaintenanceBloc>().add(LoadMoreMaintenanceTasks(
            status: _selectedFilter == 'all' ? null : _selectedFilter,
            machineId: widget.machineId,
            searchQuery: _searchQuery.isNotEmpty ? _searchQuery : null,
          ));
    }
  }

  void _onFilterChanged(String? value) {
    if (value != null) {
      setState(() {
        _selectedFilter = value;
      });
      _loadMaintenanceTasks();
    }
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
    });
    // Délai pour éviter des appels API trop fréquents
    Future.delayed(const Duration(milliseconds: 500), () {
      if (_searchQuery == query) {
        _loadMaintenanceTasks();
      }
    });
  }

  void _onRefresh() async {
    _loadMaintenanceTasks();
  }

  void _navigateToMaintenanceForm() {
    Navigator.pushNamed(context, '/maintenance/form');
  }

  void _navigateToMaintenanceDetail(MaintenanceEntity maintenance) {
    Navigator.pushNamed(
      context,
      '/maintenance/detail',
      arguments: maintenance.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppAppBar(
        title: widget.machineId != null ? 'Maintenance Machine' : 'Maintenance',
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _navigateToMaintenanceForm,
            tooltip: 'Nouvelle maintenance',
          ),
        ],
      ),
      body: Column(
        children: [
          // Filtres et recherche
          _buildFilterSection(),
          // Liste des maintenances
          Expanded(
            child: BlocConsumer<MaintenanceBloc, MaintenanceState>(
              listener: (context, state) {
                if (state is MaintenanceError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(state.message)),
                  );
                }
              },
              builder: (context, state) {
                if (state is MaintenanceLoading && state.isInitial) {
                  return const PageLoading(message: 'Chargement des maintenances...');
                } else if (state is MaintenanceError && state.isInitial) {
                  return AppErrorWidget(
                    message: state.message,
                    onRetry: _loadMaintenanceTasks,
                  );
                } else if (state is MaintenanceLoaded) {
                  return _buildMaintenanceList(state);
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToMaintenanceForm,
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildFilterSection() {
    return Container(
      padding: AppTheme.paddingMedium,
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border(
          bottom: BorderSide(
            color: AppColors.gray200,
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          // Barre de recherche
          TextField(
            onChanged: _onSearchChanged,
            decoration: InputDecoration(
              hintText: 'Rechercher une maintenance...',
              prefixIcon: const Icon(Icons.search, size: 20),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: AppTheme.borderRadiusMedium,
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: AppColors.gray100,
            ),
          ),
          const SizedBox(height: 12),
          // Filtres
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip('Toutes', 'all'),
                _buildFilterChip('En attente', 'pending'),
                _buildFilterChip('En cours', 'in_progress'),
                _buildFilterChip('Terminées', 'completed'),
                _buildFilterChip('Annulées', 'cancelled'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _selectedFilter == value;
    
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(
          label,
          style: AppTextStyles.labelSmall.copyWith(
            color: isSelected ? AppColors.onPrimary : AppColors.gray600,
          ),
        ),
        selected: isSelected,
        onSelected: (_) => _onFilterChanged(value),
        backgroundColor: AppColors.gray100,
        selectedColor: AppColors.primary,
        checkmarkColor: AppColors.onPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: AppTheme.borderRadiusSmall,
        ),
      ),
    );
  }

  Widget _buildMaintenanceList(MaintenanceLoaded state) {
    final maintenanceTasks = state.maintenanceTasks;
    
    if (maintenanceTasks.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      onRefresh: () async => _onRefresh(),
      child: ListView.builder(
        controller: _scrollController,
        padding: AppTheme.paddingMedium,
        itemCount: maintenanceTasks.length + (state.hasReachedMax ? 0 : 1),
        itemBuilder: (context, index) {
          if (index >= maintenanceTasks.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: LoadingIndicator(),
            );
          }
          
          final maintenance = maintenanceTasks[index];
          return MaintenanceCard(
            maintenance: maintenance,
            onTap: () => _navigateToMaintenanceDetail(maintenance),
            showMachineInfo: widget.machineId == null,
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.construction_outlined,
            size: 64,
            color: AppColors.gray400,
          ),
          const SizedBox(height: 16),
          Text(
            'Aucune maintenance',
            style: AppTextStyles.titleMedium.copyWith(
              color: AppColors.gray600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _selectedFilter == 'all'
                ? 'Commencez par créer votre première maintenance'
                : 'Aucune maintenance ${_getFilterLabel(_selectedFilter)}',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.gray500,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _navigateToMaintenanceForm,
            child: const Text('Créer une maintenance'),
          ),
        ],
      ),
    );
  }

  String _getFilterLabel(String filter) {
    switch (filter) {
      case 'pending': return 'en attente';
      case 'in_progress': return 'en cours';
      case 'completed': return 'terminée';
      case 'cancelled': return 'annulée';
      default: return '';
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}
