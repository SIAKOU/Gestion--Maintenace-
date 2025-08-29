// lib/presentation/pages/machines/machines_list_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:maintenance_pro/domain/entities/machine_entity.dart';
import 'package:maintenance_pro/presentation/blocs/machine/machine_bloc.dart';
import 'package:maintenance_pro/presentation/blocs/machine/machine_event.dart';
import 'package:maintenance_pro/presentation/blocs/machine/machine_state.dart';
import 'package:maintenance_pro/presentation/widgets/cards/machine_card.dart';
import 'package:maintenance_pro/presentation/widgets/common/app_appbar.dart';
import 'package:maintenance_pro/presentation/widgets/common/error_widget.dart';
import 'package:maintenance_pro/presentation/widgets/common/loading_indicator.dart';
import 'package:maintenance_pro/presentation/widgets/forms/text_field.dart';
import 'package:maintenance_pro/theme/app_theme.dart';
import 'package:maintenance_pro/theme/colors.dart';
import 'package:maintenance_pro/theme/text_styles.dart';

class MachinesListPage extends StatefulWidget {
  const MachinesListPage({super.key});

  @override
  State<MachinesListPage> createState() => _MachinesListPageState();
}

class _MachinesListPageState extends State<MachinesListPage> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedStatus = 'all';
  int _currentPage = 1;
  final int _itemsPerPage = 20;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadMachines();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _loadMachines() {
    context.read<MachineBloc>().add(LoadMachines(
          page: _currentPage,
          limit: _itemsPerPage,
          status: _selectedStatus != 'all' ? _selectedStatus : null,
          search: _searchController.text.isNotEmpty ? _searchController.text : null,
        ));
  }

  void _onScroll() {
    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      _loadMoreMachines();
    }
  }

  void _loadMoreMachines() {
    context.read<MachineBloc>().add(LoadMoreMachines(
          page: _currentPage + 1,
          limit: _itemsPerPage,
          status: _selectedStatus != 'all' ? _selectedStatus : null,
          search: _searchController.text.isNotEmpty ? _searchController.text : null,
        ));
  }

  void _refreshData() {
    _currentPage = 1;
    _loadMachines();
  }

  void _filterByStatus(String status) {
    setState(() {
      _selectedStatus = status;
      _currentPage = 1;
    });
    _loadMachines();
  }

  void _navigateToMachineDetail(MachineEntity machine) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MachineDetailPage(machineId: machine.id),
      ),
    );
  }

  void _navigateToMachineForm() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const MachineFormPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppAppBar(
        title: 'Machines',
        showBackButton: true,
      ),
      body: Column(
        children: [
          // Barre de recherche et filtres
          _buildSearchAndFilterSection(),
          // Liste des machines
          Expanded(
            child: BlocConsumer<MachineBloc, MachineState>(
              listener: (context, state) {
                if (state is MachineLoaded) {
                  _currentPage = state.currentPage;
                }
              },
              builder: (context, state) {
                if (state is MachineLoading && state.isInitial) {
                  return const PageLoading(message: 'Chargement des machines...');
                } else if (state is MachineError) {
                  return AppErrorWidget(
                    message: state.message,
                    onRetry: _refreshData,
                  );
                } else if (state is MachineLoaded) {
                  return _buildMachineList(state);
                } else if (state is MachineLoadingMore) {
                  return _buildMachineList(state.previousState);
                }
                return const SizedBox();
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToMachineForm,
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildSearchAndFilterSection() {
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
          AppTextField(
            controller: _searchController,
            label: 'Rechercher une machine',
            hintText: 'Nom, référence, localisation...',
            prefixIcon: const Icon(Icons.search, size: 20),
            onSubmitted: (value) => _refreshData(),
          ),
          const SizedBox(height: 16),
          // Filtres par statut
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildStatusFilter('all', 'Toutes'),
                const SizedBox(width: 8),
                _buildStatusFilter('operational', 'Opérationnelles'),
                const SizedBox(width: 8),
                _buildStatusFilter('maintenance', 'En maintenance'),
                const SizedBox(width: 8),
                _buildStatusFilter('breakdown', 'En panne'),
                const SizedBox(width: 8),
                _buildStatusFilter('retired', 'Retirées'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusFilter(String status, String label) {
    final isSelected = _selectedStatus == status;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) => _filterByStatus(status),
      backgroundColor: AppColors.gray100,
      selectedColor: AppColors.primary.withOpacity(0.1),
      labelStyle: AppTextStyles.labelMedium.copyWith(
        color: isSelected ? AppColors.primary : AppColors.gray600,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: AppTheme.borderRadiusSmall,
        side: BorderSide(
          color: isSelected ? AppColors.primary : AppColors.gray300,
          width: 1,
        ),
      ),
    );
  }

  Widget _buildMachineList(MachineLoaded state) {
    final machines = state.machines;
    
    if (machines.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      onRefresh: () async => _refreshData(),
      child: ListView.builder(
        controller: _scrollController,
        padding: AppTheme.paddingMedium,
        itemCount: machines.length + (state.hasReachedMax ? 0 : 1),
        itemBuilder: (context, index) {
          if (index >= machines.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: LoadingIndicator(),
            );
          }
          
          final machine = machines[index];
          return MachineCard(
            machine: machine,
            onTap: () => _navigateToMachineDetail(machine),
            showStatus: true,
            showNextMaintenance: true,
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
            Icons.build_outlined,
            size: 64,
            color: AppColors.gray400,
          ),
          const SizedBox(height: 16),
          Text(
            'Aucune machine trouvée',
            style: AppTextStyles.titleMedium.copyWith(
              color: AppColors.gray600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _selectedStatus != 'all'
                ? 'Essayez de modifier vos filtres ou créez une nouvelle machine.'
                : 'Commencez par ajouter votre première machine.',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.gray500,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          if (_selectedStatus == 'all')
            ElevatedButton(
              onPressed: _navigateToMachineForm,
              child: const Text('Ajouter une machine'),
            ),
        ],
      ),
    );
  }
}
