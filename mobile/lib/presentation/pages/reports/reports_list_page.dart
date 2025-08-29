// lib/presentation/pages/reports/reports_list_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:maintenance_pro/domain/entities/report_entity.dart';
import 'package:maintenance_pro/presentation/blocs/report/report_bloc.dart';
import 'package:maintenance_pro/presentation/blocs/report/report_event.dart';
import 'package:maintenance_pro/presentation/blocs/report/report_state.dart';
import 'package:maintenance_pro/presentation/widgets/cards/report_card.dart';
import 'package:maintenance_pro/presentation/widgets/common/app_appbar.dart';
import 'package:maintenance_pro/presentation/widgets/common/error_widget.dart';
import 'package:maintenance_pro/presentation/widgets/common/loading_indicator.dart';
import 'package:maintenance_pro/presentation/widgets/common/search_filter_bar.dart';

class ReportsListPage extends StatefulWidget {
  const ReportsListPage({super.key});

  @override
  State<ReportsListPage> createState() => _ReportsListPageState();
}

class _ReportsListPageState extends State<ReportsListPage> {
  final ScrollController _scrollController = ScrollController();
  String _searchQuery = '';
  String _statusFilter = 'all';
  int _currentPage = 1;
  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();
    _loadInitialReports();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _loadInitialReports() {
    context.read<ReportBloc>().add(LoadReports(
          page: 1,
          limit: 20,
          search: _searchQuery.isEmpty ? null : _searchQuery,
          status: _statusFilter == 'all' ? null : _statusFilter,
        ));
  }

  void _onScroll() {
    if (_scrollController.position.pixels ==
            _scrollController.position.maxScrollExtent &&
        !_isLoadingMore) {
      _loadMoreReports();
    }
  }

  void _loadMoreReports() {
    if (!_isLoadingMore) {
      setState(() => _isLoadingMore = true);
      context.read<ReportBloc>().add(LoadMoreReports(
            page: _currentPage + 1,
            limit: 20,
            search: _searchQuery.isEmpty ? null : _searchQuery,
            status: _statusFilter == 'all' ? null : _statusFilter,
          ));
    }
  }

  void _onSearch(String query) {
    setState(() {
      _searchQuery = query;
      _currentPage = 1;
    });
    context.read<ReportBloc>().add(LoadReports(
          page: 1,
          limit: 20,
          search: query.isEmpty ? null : query,
          status: _statusFilter == 'all' ? null : _statusFilter,
        ));
  }

  void _onFilterChanged(String status) {
    setState(() {
      _statusFilter = status;
      _currentPage = 1;
    });
    context.read<ReportBloc>().add(LoadReports(
          page: 1,
          limit: 20,
          search: _searchQuery.isEmpty ? null : _searchQuery,
          status: status == 'all' ? null : status,
        ));
  }

  void _onRefresh() {
    setState(() => _currentPage = 1);
    _loadInitialReports();
  }

  void _navigateToReportDetail(ReportEntity report) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ReportDetailPage(reportId: report.id),
      ),
    );
  }

  void _navigateToCreateReport() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ReportFormPage(),
      ),
    ).then((_) => _onRefresh());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppAppBar(
        title: 'Rapports de Maintenance',
        showBackButton: true,
      ),
      body: BlocConsumer<ReportBloc, ReportState>(
        listener: (context, state) {
          if (state is ReportLoaded) {
            setState(() {
              _currentPage = state.currentPage;
              _isLoadingMore = false;
            });
          }
        },
        builder: (context, state) {
          return Column(
            children: [
              // Barre de recherche et filtres
              SearchFilterBar(
                onSearchChanged: _onSearch,
                onFilterChanged: _onFilterChanged,
                filterOptions: const [
                  {'value': 'all', 'label': 'Tous'},
                  {'value': 'draft', 'label': 'Brouillons'},
                  {'value': 'submitted', 'label': 'Soumis'},
                  {'value': 'approved', 'label': 'Approuvés'},
                  {'value': 'rejected', 'label': 'Rejetés'},
                ],
                initialFilter: _statusFilter,
              ),

              // Contenu principal
              Expanded(
                child: _buildContent(state),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToCreateReport,
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildContent(ReportState state) {
    if (state is ReportLoading && state.reports.isEmpty) {
      return const PageLoading(message: 'Chargement des rapports...');
    }

    if (state is ReportError && state.reports.isEmpty) {
      return AppErrorWidget(
        message: state.message,
        onRetry: _loadInitialReports,
      );
    }

    final reports = state.reports;

    if (reports.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      onRefresh: () async => _onRefresh(),
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.all(16),
        itemCount: reports.length + (_isLoadingMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == reports.length) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: LoadingIndicator()),
            );
          }

          final report = reports[index];
          return ReportCard(
            report: report,
            onTap: () => _navigateToReportDetail(report),
            showMachineInfo: true,
            showTechnicianInfo: true,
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
          const Icon(
            Icons.assignment_outlined,
            size: 64,
            color: Colors.grey,
          ),
          const SizedBox(height: 16),
          Text(
            _searchQuery.isEmpty && _statusFilter == 'all'
                ? 'Aucun rapport trouvé'
                : 'Aucun résultat pour votre recherche',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _searchQuery.isEmpty && _statusFilter == 'all'
                ? 'Commencez par créer votre premier rapport'
                : 'Essayez de modifier vos critères de recherche',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 24),
          if (_searchQuery.isEmpty && _statusFilter == 'all')
            ElevatedButton(
              onPressed: _navigateToCreateReport,
              child: const Text('Créer un rapport'),
            ),
        ],
      ),
    );
  }
}
