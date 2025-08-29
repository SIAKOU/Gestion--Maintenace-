// lib/presentation/pages/maintenance/maintenance_form_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:maintenance_pro/domain/entities/maintenance_entity.dart';
import 'package:maintenance_pro/presentation/blocs/maintenance/maintenance_bloc.dart';
import 'package:maintenance_pro/presentation/blocs/maintenance/maintenance_event.dart';
import 'package:maintenance_pro/presentation/blocs/maintenance/maintenance_state.dart';
import 'package:maintenance_pro/presentation/widgets/common/app_appbar.dart';
import 'package:maintenance_pro/presentation/widgets/common/loading_indicator.dart';
import 'package:maintenance_pro/presentation/widgets/forms/date_picker.dart';
import 'package:maintenance_pro/presentation/widgets/forms/file_picker.dart';
import 'package:maintenance_pro/presentation/widgets/forms/text_field.dart';
import 'package:maintenance_pro/theme/app_theme.dart';
import 'package:maintenance_pro/theme/colors.dart';
import 'package:maintenance_pro/theme/text_styles.dart';

class MaintenanceFormPage extends StatefulWidget {
  final String? maintenanceId;

  const MaintenanceFormPage({super.key, this.maintenanceId});

  @override
  State<MaintenanceFormPage> createState() => _MaintenanceFormPageState();
}

class _MaintenanceFormPageState extends State<MaintenanceFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _machineIdController = TextEditingController();
  final _technicianIdController = TextEditingController();
  final _estimatedDurationController = TextEditingController();

  DateTime? _scheduledDate;
  String _selectedType = 'preventive';
  String _selectedPriority = 'medium';
  String _selectedStatus = 'pending';
  List<PlatformFile> _attachments = [];

  @override
  void initState() {
    super.initState();
    
    // Si nous modifions une maintenance existante, charger les données
    if (widget.maintenanceId != null) {
      context.read<MaintenanceBloc>().add(
          LoadMaintenanceDetail(widget.maintenanceId!));
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _machineIdController.dispose();
    _technicianIdController.dispose();
    _estimatedDurationController.dispose();
    super.dispose();
  }

  void _onScheduledDateSelected(DateTime date) {
    setState(() {
      _scheduledDate = date;
    });
  }

  void _onTypeChanged(String? value) {
    if (value != null) {
      setState(() {
        _selectedType = value;
      });
    }
  }

  void _onPriorityChanged(String? value) {
    if (value != null) {
      setState(() {
        _selectedPriority = value;
      });
    }
  }

  void _onStatusChanged(String? value) {
    if (value != null) {
      setState(() {
        _selectedStatus = value;
      });
    }
  }

  void _onFilesSelected(List<PlatformFile> files) {
    setState(() {
      _attachments = files;
    });
  }

  void _onSubmit() {
    if (_formKey.currentState?.validate() ?? false) {
      final maintenance = MaintenanceEntity(
        id: widget.maintenanceId ?? '',
        title: _titleController.text,
        description: _descriptionController.text,
        type: _selectedType,
        priority: _selectedPriority,
        status: _selectedStatus,
        scheduledDate: _scheduledDate,
        estimatedDuration: int.tryParse(_estimatedDurationController.text),
        machineId: _machineIdController.text.isEmpty 
            ? null 
            : _machineIdController.text,
        technicianId: _technicianIdController.text.isEmpty 
            ? null 
            : _technicianIdController.text,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      if (widget.maintenanceId != null) {
        context.read<MaintenanceBloc>().add(
            UpdateMaintenance(maintenance));
      } else {
        context.read<MaintenanceBloc>().add(
            CreateMaintenance(maintenance));
      }
    }
  }

  void _populateForm(MaintenanceEntity maintenance) {
    _titleController.text = maintenance.title;
    _descriptionController.text = maintenance.description ?? '';
    _selectedType = maintenance.type ?? 'preventive';
    _selectedPriority = maintenance.priority;
    _selectedStatus = maintenance.status;
    _scheduledDate = maintenance.scheduledDate;
    
    if (maintenance.estimatedDuration != null) {
      _estimatedDurationController.text = 
          maintenance.estimatedDuration!.toString();
    }
    
    if (maintenance.machineId != null) {
      _machineIdController.text = maintenance.machineId!;
    }
    
    if (maintenance.technicianId != null) {
      _technicianIdController.text = maintenance.technicianId!;
    }
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Ce champ est requis';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppAppBar(
        title: widget.maintenanceId != null 
            ? 'Modifier la maintenance' 
            : 'Nouvelle maintenance',
        showBackButton: true,
      ),
      body: BlocListener<MaintenanceBloc, MaintenanceState>(
        listener: (context, state) {
          if (state is MaintenanceDetailLoaded) {
            _populateForm(state.maintenance);
          } else if (state is MaintenanceOperationSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(widget.maintenanceId != null
                    ? 'Maintenance modifiée avec succès'
                    : 'Maintenance créée avec succès'),
              ),
            );
            Navigator.pop(context);
          } else if (state is MaintenanceError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        child: SingleChildScrollView(
          padding: AppTheme.paddingMedium,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Titre
                AppTextField(
                  controller: _titleController,
                  label: 'Titre de la maintenance',
                  hintText: 'Ex: Révision périodique machine X',
                  validator: _requiredValidator,
                  isRequired: true,
                ),
                const SizedBox(height: 16),
                // Description
                AppTextField(
                  controller: _descriptionController,
                  label: 'Description',
                  hintText: 'Décrivez les travaux à effectuer...',
                  maxLines: 4,
                ),
                const SizedBox(height: 16),
                // Type de maintenance
                _buildDropdownField(
                  label: 'Type de maintenance',
                  value: _selectedType,
                  items: const [
                    DropdownMenuItem(value: 'preventive', child: Text('Préventive')),
                    DropdownMenuItem(value: 'corrective', child: Text('Corrective')),
                    DropdownMenuItem(value: 'predictive', child: Text('Prédictive')),
                  ],
                  onChanged: _onTypeChanged,
                ),
                const SizedBox(height: 16),
                // Priorité
                _buildDropdownField(
                  label: 'Priorité',
                  value: _selectedPriority,
                  items: const [
                    DropdownMenuItem(value: 'low', child: Text('Basse')),
                    DropdownMenuItem(value: 'medium', child: Text('Moyenne')),
                    DropdownMenuItem(value: 'high', child: Text('Haute')),
                    DropdownMenuItem(value: 'critical', child: Text('Critique')),
                  ],
                  onChanged: _onPriorityChanged,
                ),
                const SizedBox(height: 16),
                // Statut
                _buildDropdownField(
                  label: 'Statut',
                  value: _selectedStatus,
                  items: const [
                    DropdownMenuItem(value: 'pending', child: Text('En attente')),
                    DropdownMenuItem(value: 'in_progress', child: Text('En cours')),
                    DropdownMenuItem(value: 'completed', child: Text('Terminée')),
                    DropdownMenuItem(value: 'cancelled', child: Text('Annulée')),
                  ],
                  onChanged: _onStatusChanged,
                ),
                const SizedBox(height: 16),
                // Date planifiée
                AppDatePicker(
                  label: 'Date planifiée',
                  initialDate: _scheduledDate,
                  onDateSelected: _onScheduledDateSelected,
                  isRequired: true,
                ),
                const SizedBox(height: 16),
                // Durée estimée
                AppTextField(
                  controller: _estimatedDurationController,
                  label: 'Durée estimée (minutes)',
                  hintText: '120',
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                ),
                const SizedBox(height: 16),
                // ID Machine
                AppTextField(
                  controller: _machineIdController,
                  label: 'ID Machine',
                  hintText: 'ID de la machine concernée',
                ),
                const SizedBox(height: 16),
                // ID Technicien
                AppTextField(
                  controller: _technicianIdController,
                  label: 'ID Technicien',
                  hintText: 'ID du technicien assigné',
                ),
                const SizedBox(height: 16),
                // Pièces jointes
                AppFilePicker(
                  label: 'Pièces jointes',
                  hintText: 'Ajouter des documents ou images',
                  allowMultiple: true,
                  onFilesSelected: _onFilesSelected,
                ),
                const SizedBox(height: 32),
                // Bouton de soumission
                BlocBuilder<MaintenanceBloc, MaintenanceState>(
                  builder: (context, state) {
                    if (state is MaintenanceLoading) {
                      return const Center(child: LoadingIndicator());
                    }
                    
                    return ElevatedButton(
                      onPressed: _onSubmit,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50),
                      ),
                      child: Text(
                        widget.maintenanceId != null
                            ? 'Modifier la maintenance'
                            : 'Créer la maintenance',
                        style: AppTextStyles.buttonMedium,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String value,
    required List<DropdownMenuItem<String>> items,
    required ValueChanged<String?> onChanged,
  }) {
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
        Container(
          decoration: BoxDecoration(
            color: AppColors.gray100,
            borderRadius: AppTheme.borderRadiusMedium,
          ),
          child: DropdownButtonFormField<String>(
            value: value,
            items: items,
            onChanged: onChanged,
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              border: OutlineInputBorder(
                borderRadius: AppTheme.borderRadiusMedium,
                borderSide: BorderSide.none,
              ),
            ),
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}
