// lib/presentation/pages/reports/report_form_page.dart
// ignore_for_file: unnecessary_null_comparison

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:file_picker/file_picker.dart';
import 'package:maintenance_pro/domain/entities/machine_entity.dart';
import 'package:maintenance_pro/domain/entities/report_entity.dart';
import 'package:maintenance_pro/presentation/blocs/machine/machine_bloc.dart';
import 'package:maintenance_pro/presentation/blocs/report/report_bloc.dart';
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
  final _actionsTakenController = TextEditingController();
  final _observationsController = TextEditingController();

  String? _selectedMachineId;
  String _selectedPriority = 'medium';
  DateTime? _completionDate;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  List<PlatformFile> _attachments = [];

  bool _isEditing = false;

  // Calcul de la durée en minutes
  int get _calculatedDuration {
    if (_startTime != null && _endTime != null) {
      final startMinutes = _startTime!.hour * 60 + _startTime!.minute;
      final endMinutes = _endTime!.hour * 60 + _endTime!.minute;
      final diff = endMinutes - startMinutes;
      return diff > 0 ? diff : diff + (24 * 60); // Gestion du passage à minuit
    }
    return 60; // Valeur par défaut
  }

  @override
  void initState() {
    super.initState();
    _isEditing = widget.report != null;
    _initializeForm();
    context.read<MachineBloc>().add(const LoadMachines());
  }

  void _initializeForm() {
    if (_isEditing) {
      final report = widget.report!;
      _titleController.text = report.title;
      _descriptionController.text = report.description ?? '';
      _workTypeController.text = report.workType;
      _actionsTakenController.text = report.actionsTaken;
      _observationsController.text = report.observations ?? '';
      _selectedMachineId = report.machineId;
      _selectedPriority = report.priority;
      _completionDate = report.completedAt;
      if (report.startTime != null) {
        _startTime = TimeOfDay.fromDateTime(report.startTime);
      }
      if (report.endTime != null) {
        _endTime = TimeOfDay.fromDateTime(report.endTime);
      }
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
      // Traitement des pièces jointes - préparation pour upload
      final attachmentNames = _attachments.map((f) => f.name).toList();
      
      final workDate = _completionDate ?? DateTime.now();
      final reportEntity = ReportEntity(
        id: _isEditing ? widget.report!.id : '',
        title: _titleController.text,
        workDate: workDate,
        startTime: _startTime != null 
            ? DateTime(workDate.year, workDate.month, workDate.day, _startTime!.hour, _startTime!.minute)
            : DateTime.now(),
        endTime: _endTime != null 
            ? DateTime(workDate.year, workDate.month, workDate.day, _endTime!.hour, _endTime!.minute)
            : DateTime.now(),
        duration: _calculatedDuration,
        machineId: _selectedMachineId!,
        technicianId: _getCurrentTechnicianId(),
        workType: _workTypeController.text.isEmpty 
            ? 'maintenance' 
            : _workTypeController.text,
        problemDescription: _descriptionController.text.isEmpty 
            ? 'Aucune description fournie' 
            : _descriptionController.text,
        actionsTaken: _actionsTakenController.text.isEmpty
            ? 'Actions réalisées selon le plan de maintenance'
            : _actionsTakenController.text,
        observations: _observationsController.text.isEmpty
            ? (attachmentNames.isNotEmpty 
                ? 'Pièces jointes: ${attachmentNames.join(', ')}'
                : null)
            : '${_observationsController.text}${attachmentNames.isNotEmpty ? '\n\nPièces jointes: ${attachmentNames.join(', ')}' : ''}',
        priority: _selectedPriority,
        status: 'submitted',
        completedAt: _completionDate,
        createdAt: _isEditing ? widget.report!.createdAt : DateTime.now(),
        updatedAt: DateTime.now(),
      );

      if (_isEditing) {
        context.read<ReportBloc>().add(
              UpdateReport(widget.report!.id, reportEntity),
            );
      } else {
        context.read<ReportBloc>().add(CreateReport(reportEntity));
      }
    }
  }

  void _onSaveDraft() {
    if (_titleController.text.isNotEmpty && _selectedMachineId != null) {
      final workDate = _completionDate ?? DateTime.now();
      final reportEntity = ReportEntity(
        id: _isEditing ? widget.report!.id : '',
        title: _titleController.text,
        workDate: workDate,
        startTime: _startTime != null 
            ? DateTime(workDate.year, workDate.month, workDate.day, _startTime!.hour, _startTime!.minute)
            : DateTime.now(),
        endTime: _endTime != null 
            ? DateTime(workDate.year, workDate.month, workDate.day, _endTime!.hour, _endTime!.minute)
            : DateTime.now(),
        duration: _calculatedDuration,
        machineId: _selectedMachineId!,
        technicianId: _getCurrentTechnicianId(),
        workType: _workTypeController.text.isEmpty 
            ? 'maintenance' 
            : _workTypeController.text,
        problemDescription: _descriptionController.text.isEmpty 
            ? 'Aucune description fournie' 
            : _descriptionController.text,
        actionsTaken: _actionsTakenController.text.isEmpty
            ? 'Actions réalisées selon le plan de maintenance'
            : _actionsTakenController.text,
        observations: _observationsController.text.isEmpty 
            ? null 
            : _observationsController.text,
        priority: _selectedPriority,
        status: 'draft',
        completedAt: _completionDate,
        createdAt: _isEditing ? widget.report!.createdAt : DateTime.now(),
        updatedAt: DateTime.now(),
      );

      if (_isEditing) {
        context.read<ReportBloc>().add(
              UpdateReport(widget.report!.id, reportEntity),
            );
      } else {
        context.read<ReportBloc>().add(CreateReport(reportEntity));
      }
    }
  }

  // Récupère l'ID du technicien connecté
  String _getCurrentTechnicianId() {
    // Intégration avec le système d'authentification
    // Note: Cette implémentation devra être adaptée selon votre AuthBloc
    try {
      // Si vous avez un AuthBloc, décommentez la ligne suivante :
      // return context.read<AuthBloc>().state.user?.id ?? 'unknown-user';
      
      // Pour l'instant, retourne un ID par défaut
      // Dans un environnement réel, ceci devrait être remplacé par l'ID réel
      return 'current-technician-id';
    } catch (e) {
      // Gestion d'erreur si l'authentification échoue
      debugPrint('Erreur lors de la récupération de l\'ID utilisateur: $e');
      return 'unknown-user';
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

                // Priorité
                _buildPrioritySelector(),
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

                // Heures de début et fin
                Row(
                  children: [
                    Expanded(child: _buildTimeSelector('Heure de début', _startTime, (time) {
                      setState(() => _startTime = time);
                    })),
                    const SizedBox(width: 16),
                    Expanded(child: _buildTimeSelector('Heure de fin', _endTime, (time) {
                      setState(() => _endTime = time);
                    })),
                  ],
                ),
                const SizedBox(height: 20),

                // Durée calculée (affichage)
                if (_startTime != null && _endTime != null)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.info.withValues(alpha: 0.1),
                      borderRadius: AppTheme.borderRadiusSmall,
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.timer, size: 20, color: AppColors.info),
                        const SizedBox(width: 8),
                        Text(
                          'Durée calculée: $_calculatedDuration minutes',
                          style: AppTextStyles.labelMedium.copyWith(
                            color: AppColors.info,
                          ),
                        ),
                      ],
                    ),
                  ),
                if (_startTime != null && _endTime != null)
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

                // Actions prises
                AppTextField(
                  controller: _actionsTakenController,
                  label: 'Actions prises',
                  hintText: 'Décrivez les actions réalisées...',
                  maxLines: 3,
                  keyboardType: TextInputType.multiline,
                ),
                const SizedBox(height: 20),

                // Observations
                AppTextField(
                  controller: _observationsController,
                  label: 'Observations',
                  hintText: 'Observations additionnelles...',
                  maxLines: 3,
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
                decoration: const BoxDecoration(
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
                  color: AppColors.error.withValues(alpha: 0.1),
                  borderRadius: AppTheme.borderRadiusMedium,
                  border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
                ),
                child: Text(
                  'Erreur lors du chargement des machines: ${state.message}',
                  style: AppTextStyles.bodySmall.copyWith(color: AppColors.error),
                ),
              );
            }

            if (state is! MachineLoaded) {
              return const SizedBox.shrink();
            }
            
            final machines = state.machines;
            final selectedMachine = machines.firstWhere(
              (machine) => machine.id == _selectedMachineId,
              orElse: () => MachineEntity.empty(),
            );

            return Container(
              decoration: const BoxDecoration(
                color: AppColors.gray100,
                borderRadius: AppTheme.borderRadiusMedium,
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButtonFormField<MachineEntity>(
                  initialValue: selectedMachine.id.isNotEmpty ? selectedMachine : null,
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
                  decoration: const InputDecoration(
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: AppTheme.borderRadiusMedium,
                      borderSide: BorderSide.none,
                    ),
                    errorStyle: TextStyle(
                      color: AppColors.error,
                      fontSize: 12,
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

  Widget _buildPrioritySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Priorité',
          style: AppTextStyles.labelMedium.copyWith(
            color: AppColors.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: const BoxDecoration(
            color: AppColors.gray100,
            borderRadius: AppTheme.borderRadiusMedium,
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButtonFormField<String>(
              initialValue: _selectedPriority,
              items: const [
                DropdownMenuItem(value: 'low', child: Text('🟢 Faible')),
                DropdownMenuItem(value: 'medium', child: Text('🟡 Moyenne')),
                DropdownMenuItem(value: 'high', child: Text('🔴 Élevée')),
                DropdownMenuItem(value: 'urgent', child: Text('🚨 Urgente')),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedPriority = value ?? 'medium';
                });
              },
              decoration: const InputDecoration(
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                border: OutlineInputBorder(
                  borderRadius: AppTheme.borderRadiusMedium,
                  borderSide: BorderSide.none,
                ),
              ),
              style: AppTextStyles.bodyMedium,
              isExpanded: true,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTimeSelector(String label, TimeOfDay? selectedTime, Function(TimeOfDay?) onTimeSelected) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.labelMedium.copyWith(
            color: AppColors.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () async {
            final TimeOfDay? picked = await showTimePicker(
              context: context,
              initialTime: selectedTime ?? TimeOfDay.now(),
            );
            if (picked != null) {
              onTimeSelected(picked);
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: const BoxDecoration(
              color: AppColors.gray100,
              borderRadius: AppTheme.borderRadiusMedium,
            ),
            child: Row(
              children: [
                const Icon(Icons.access_time, size: 20, color: AppColors.gray600),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    selectedTime?.format(context) ?? 'Sélectionner',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: selectedTime != null ? AppColors.onSurface : AppColors.gray600,
                    ),
                  ),
                ),
              ],
            ),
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
    _actionsTakenController.dispose();
    _observationsController.dispose();
    super.dispose();
  }
}
