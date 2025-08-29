// lib/presentation/pages/reports/report_form_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:maintenance_pro/domain/entities/machine_entity.dart';
import 'package:maintenance_pro/domain/entities/report_entity.dart';
import 'package:maintenance_pro/presentation/blocs/machine/machine_bloc.dart';
import 'package:maintenance_pro/presentation/blocs/machine/machine_event.dart';
import 'package:maintenance_pro/presentation/blocs/machine/machine_state.dart';
import 'package:maintenance_pro/presentation/blocs/report/report_bloc.dart';
import 'package:maintenance_pro/presentation/blocs/report/report_event.dart';
import 'package:maintenance_pro/presentation/blocs/report/report_state.dart';
import 'package:maintenance_pro/presentation/widgets/common/app_appbar.dart';
import 'package:maintenance_pro/presentation/widgets/common/loading_indicator.dart';
import 'package:maintenance_pro/presentation/widgets/forms/text_field.dart';
import 'package:maintenance_pro/presentation/widgets/forms/date_picker.dart';
import 'package:maintenance_pro/presentation/widgets/forms/file_picker.dart';
import 'package:maintenance_pro/theme/app_theme.dart';
import 'package:maintenance_pro/theme/colors.dart';
import 'package:maintenance_pro/theme/text_styles.dart';

class ReportFormPage extends StatefulWidget {
  final ReportEntity? report;

  const ReportFormPage({super.key, this.report});

  @override
  State<ReportFormPage> createState() => _ReportFormPageState();
}

class _ReportFormPageState extends State<ReportFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _workTypeController = TextEditingController();

  String? _selectedMachineId;
  DateTime? _completionDate;
  List<PlatformFile> _attachments = [];

  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _isEditing = widget.report != null;
    _initializeForm();
    context.read<MachineBloc>().add(LoadMachines());
  }

  void _initializeForm() {
    if (_isEditing) {
      final report = widget.report!;
      _titleController.text = report.title;
      _descriptionController.text = report.description ?? '';
      _workTypeController.text = report.workType ?? '';
      _selectedMachineId = report.machineId;
      _completionDate = report.completedAt;
    }
  }

  void _onMachineSelected(MachineEntity? machine) {
    setState(() {
      _selectedMachineId = machine?.id;
    });
  }

  void _onFilesSelected(List<PlatformFile> files) {
    setState(() {
      _attachments = files;
    });
  }

  void _onSubmit() {
    if (_formKey.currentState?.validate() ?? false) {
      final reportData = {
        'title': _titleController.text,
        'description': _descriptionController.text.isEmpty 
            ? null 
            : _descriptionController.text,
        'machineId': _selectedMachineId,
        'workType': _workTypeController.text.isEmpty 
            ? null 
            : _workTypeController.text,
        'completedAt': _completionDate,
        'attachments': _attachments,
      };

      if (_isEditing) {
        context.read<ReportBloc>().add(
              UpdateReport(widget.report!.id, reportData),
            );
      } else {
        context.read<ReportBloc>().add(CreateReport(reportData));
      }
    }
  }

  void _onSaveDraft() {
    if (_formKey.currentState?.validate() ?? false) {
      final reportData = {
        'title': _titleController.text,
        'description': _descriptionController.text.isEmpty 
            ? null 
            : _descriptionController.text,
        'machineId': _selectedMachineId,
        'workType': _workTypeController.text.isEmpty 
            ? null 
            : _workTypeController.text,
        'completedAt': _completionDate,
        'attachments': _attachments,
        'status': 'draft',
      };

      if (_isEditing) {
        context.read<ReportBloc>().add(
              UpdateReport(widget.report!.id, reportData),
            );
      } else {
        context.read<ReportBloc>().add(CreateReport(reportData));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppAppBar(
        title: _isEditing ? 'Modifier le rapport' : 'Nouveau rapport',
        showBackButton: true,
      ),
      body: BlocListener<ReportBloc, ReportState>(
        listener: (context, state) {
          if (state is ReportOperationSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
            Navigator.pop(context);
          }
        },
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Titre
                AppTextField(
                  controller: _titleController,
                  label: 'Titre du rapport',
                  hintText: 'Entrez le titre du rapport',
                  isRequired: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Le titre est requis';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // Machine
                _buildMachineSelector(),
                const SizedBox(height: 20),

                // Type de travail
                AppTextField(
                  controller: _workTypeController,
                  label: 'Type de travail',
                  hintText: 'Ex: Maintenance préventive, Réparation, Inspection',
                ),
                const SizedBox(height: 20),

                // Date de complétion
                AppDatePicker(
                  label: 'Date de complétion',
                  initialDate: _completionDate,
                  onDateSelected: (date) {
                    setState(() {
                      _completionDate = date;
                    });
                  },
                ),
                const SizedBox(height: 20),

                // Description
                AppTextField(
                  controller: _descriptionController,
                  label: 'Description',
                  hintText: 'Décrivez les travaux effectués...',
                  maxLines: 5,
                  keyboardType: TextInputType.multiline,
                ),
                const SizedBox(height: 20),

                // Pièces jointes
                AppFilePicker(
                  label: 'Pièces jointes',
                  hintText: 'Ajouter des photos ou documents',
                  allowMultiple: true,
                  onFilesSelected: _onFilesSelected,
                ),
                const SizedBox(height: 32),

                // Boutons d'action
                _buildActionButtons(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMachineSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Machine *',
          style: AppTextStyles.labelMedium.copyWith(
            color: AppColors.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        BlocBuilder<MachineBloc, MachineState>(
          builder: (context, state) {
            if (state is MachineLoading) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.gray100,
                  borderRadius: AppTheme.borderRadiusMedium,
                ),
                child: const Row(
                  children: [
                    LoadingIndicator(size: 20),
                    SizedBox(width: 12),
                    Text('Chargement des machines...'),
                  ],
                ),
              );
            }

            if (state is MachineError) {
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.1),
                  borderRadius: AppTheme.borderRadiusMedium,
                  border: Border.all(color: AppColors.error.withOpacity(0.3)),
                ),
                child: Text(
                  'Erreur lors du chargement des machines: ${state.message}',
                  style: AppTextStyles.bodySmall.copyWith(color: AppColors.error),
                ),
              );
            }

            final machines = state.machines;
            final selectedMachine = machines.firstWhere(
              (machine) => machine.id == _selectedMachineId,
              orElse: () => MachineEntity.empty(),
            );

            return Container(
              decoration: BoxDecoration(
                color: AppColors.gray100,
                borderRadius: AppTheme.borderRadiusMedium,
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButtonFormField<MachineEntity>(
                  value: selectedMachine.id.isNotEmpty ? selectedMachine : null,
                  items: machines.map((machine) {
                    return DropdownMenuItem<MachineEntity>(
                      value: machine,
                      child: Text(
                        '${machine.name} (${machine.reference})',
                        style: AppTextStyles.bodyMedium,
                      ),
                    );
                  }).toList(),
                  onChanged: _onMachineSelected,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: AppTheme.borderRadiusMedium,
                      borderSide: BorderSide.none,
                    ),
                    errorStyle: AppTextStyles.labelSmall.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                  style: AppTextStyles.bodyMedium,
                  isExpanded: true,
                  hint: const Text('Sélectionnez une machine'),
                  validator: (value) {
                    if (value == null) {
                      return 'La machine est requise';
                    }
                    return null;
                  },
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        if (!_isEditing)
          Expanded(
            child: OutlinedButton(
              onPressed: _onSaveDraft,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                side: const BorderSide(color: AppColors.gray400),
              ),
              child: const Text('Enregistrer comme brouillon'),
            ),
          ),
        if (!_isEditing) const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: _onSubmit,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: Text(_isEditing ? 'Mettre à jour' : 'Soumettre le rapport'),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _workTypeController.dispose();
    super.dispose();
  }
}
