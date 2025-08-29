// lib/presentation/pages/machines/machine_form_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:maintenance_pro/domain/entities/machine_entity.dart';
import 'package:maintenance_pro/presentation/blocs/machine/machine_bloc.dart';
import 'package:maintenance_pro/presentation/blocs/machine/machine_event.dart';
import 'package:maintenance_pro/presentation/blocs/machine/machine_state.dart';
import 'package:maintenance_pro/presentation/widgets/common/app_appbar.dart';
import 'package:maintenance_pro/presentation/widgets/common/loading_indicator.dart';
import 'package:maintenance_pro/presentation/widgets/forms/date_picker.dart';
import 'package:maintenance_pro/presentation/widgets/forms/file_picker.dart';
import 'package:maintenance_pro/presentation/widgets/forms/text_field.dart';
import 'package:maintenance_pro/theme/app_theme.dart';
import 'package:maintenance_pro/theme/colors.dart';
import 'package:maintenance_pro/theme/text_styles.dart';

class MachineFormPage extends StatefulWidget {
  final MachineEntity? machine;

  const MachineFormPage({super.key, this.machine});

  @override
  State<MachineFormPage> createState() => _MachineFormPageState();
}

class _MachineFormPageState extends State<MachineFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _referenceController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  final _manufacturerController = TextEditingController();
  final _modelController = TextEditingController();
  final _serialNumberController = TextEditingController();
  final _maintenanceIntervalController = TextEditingController();

  DateTime? _installationDate;
  DateTime? _nextMaintenanceDate;
  String _status = 'operational';
  XFile? _selectedImage;
  List<PlatformFile> _selectedFiles = [];

  @override
  void initState() {
    super.initState();
    _initializeForm();
  }

  void _initializeForm() {
    if (widget.machine != null) {
      final machine = widget.machine!;
      _nameController.text = machine.name;
      _referenceController.text = machine.reference;
      _descriptionController.text = machine.description;
      _locationController.text = machine.location;
      _manufacturerController.text = machine.manufacturer ?? '';
      _modelController.text = machine.model ?? '';
      _serialNumberController.text = machine.serialNumber ?? '';
      _installationDate = machine.installationDate;
      _nextMaintenanceDate = machine.nextMaintenanceDate;
      _maintenanceIntervalController.text =
          machine.maintenanceIntervalDays?.toString() ?? '';
      _status = machine.status;
    }
  }

  Future<void> _pickImage() async {
    try {
      final image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (image != null) {
        setState(() {
          _selectedImage = image;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de la sélection de l\'image: $e')),
      );
    }
  }

  void _removeImage() {
    setState(() {
      _selectedImage = null;
    });
  }

  void _onFilesSelected(List<PlatformFile> files) {
    setState(() {
      _selectedFiles = files;
    });
  }

  void _submitForm() {
    if (_formKey.currentState?.validate() ?? false) {
      final machineData = {
        'name': _nameController.text,
        'reference': _referenceController.text,
        'description': _descriptionController.text,
        'location': _locationController.text,
        'manufacturer': _manufacturerController.text.isNotEmpty
            ? _manufacturerController.text
            : null,
        'model':
            _modelController.text.isNotEmpty ? _modelController.text : null,
        'serialNumber': _serialNumberController.text.isNotEmpty
            ? _serialNumberController.text
            : null,
        'installationDate': _installationDate,
        'nextMaintenanceDate': _nextMaintenanceDate,
        'maintenanceIntervalDays': _maintenanceIntervalController.text.isNotEmpty
            ? int.tryParse(_maintenanceIntervalController.text)
            : null,
        'status': _status,
      };

      if (widget.machine == null) {
        // Création d'une nouvelle machine
        context.read<MachineBloc>().add(CreateMachine(machineData));
      } else {
        // Modification d'une machine existante
        context
            .read<MachineBloc>()
            .add(UpdateMachine(widget.machine!.id, machineData));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppAppBar(
        title: widget.machine == null ? 'Nouvelle machine' : 'Modifier machine',
        showBackButton: true,
      ),
      body: BlocListener<MachineBloc, MachineState>(
        listener: (context, state) {
          if (state is MachineCreated) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Machine créée avec succès')),
            );
            Navigator.pop(context);
          } else if (state is MachineUpdated) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Machine modifiée avec succès')),
            );
            Navigator.pop(context);
          } else if (state is MachineError) {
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
                // Image de la machine
                _buildImageSection(),
                const SizedBox(height: 24),
                // Informations obligatoires
                _buildRequiredInfoSection(),
                const SizedBox(height: 24),
                // Informations supplémentaires
                _buildAdditionalInfoSection(),
                const SizedBox(height: 24),
                // Maintenance
                _buildMaintenanceSection(),
                const SizedBox(height: 24),
                // Statut
                _buildStatusSection(),
                const SizedBox(height: 32),
                // Bouton de soumission
                _buildSubmitButton(),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImageSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Image de la machine',
          style: AppTextStyles.labelMedium.copyWith(
            color: AppColors.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: _pickImage,
          child: Container(
            width: double.infinity,
            height: 200,
            decoration: BoxDecoration(
              color: AppColors.gray100,
              borderRadius: AppTheme.borderRadiusMedium,
              border: Border.all(
                color: AppColors.gray300,
                width: 1,
              ),
            ),
            child: _selectedImage != null
                ? Image.file(
                    File(_selectedImage!.path),
                    fit: BoxFit.cover,
                  )
                : widget.machine?.imageUrl != null
                    ? Image.network(
                        widget.machine!.imageUrl!,
                        fit: BoxFit.cover,
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.camera_alt,
                            size: 40,
                            color: AppColors.gray400,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Ajouter une image',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.gray500,
                            ),
                          ),
                        ],
                      ),
          ),
        ),
        if (_selectedImage != null || widget.machine?.imageUrl != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: TextButton(
              onPressed: _removeImage,
              child: Text(
                'Supprimer l\'image',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.error,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildRequiredInfoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Informations obligatoires',
          style: AppTextStyles.titleSmall.copyWith(
            color: AppColors.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: _nameController,
          label: 'Nom de la machine',
          isRequired: true,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Le nom est obligatoire';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: _referenceController,
          label: 'Référence',
          isRequired: true,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'La référence est obligatoire';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: _descriptionController,
          label: 'Description',
          isRequired: true,
          maxLines: 3,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'La description est obligatoire';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: _locationController,
          label: 'Localisation',
          isRequired: true,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'La localisation est obligatoire';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildAdditionalInfoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Informations supplémentaires',
          style: AppTextStyles.titleSmall.copyWith(
            color: AppColors.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: _manufacturerController,
          label: 'Fabricant',
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: _modelController,
          label: 'Modèle',
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: _serialNumberController,
          label: 'Numéro de série',
        ),
        const SizedBox(height: 16),
        AppDatePicker(
          label: 'Date d\'installation',
          initialDate: _installationDate,
          onDateSelected: (date) {
            setState(() {
              _installationDate = date;
            });
          },
        ),
      ],
    );
  }

  Widget _buildMaintenanceSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Maintenance',
          style: AppTextStyles.titleSmall.copyWith(
            color: AppColors.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        AppDatePicker(
          label: 'Prochaine maintenance',
          initialDate: _nextMaintenanceDate,
          onDateSelected: (date) {
            setState(() {
              _nextMaintenanceDate = date;
            });
          },
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: _maintenanceIntervalController,
          label: 'Intervalle de maintenance (jours)',
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        ),
      ],
    );
  }

  Widget _buildStatusSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Statut',
          style: AppTextStyles.titleSmall.copyWith(
            color: AppColors.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _status,
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.gray100,
            border: OutlineInputBorder(
              borderRadius: AppTheme.borderRadiusMedium,
              borderSide: BorderSide.none,
            ),
          ),
          items: [
            _buildStatusDropdownItem('operational', 'Opérationnel'),
            _buildStatusDropdownItem('maintenance', 'En maintenance'),
            _buildStatusDropdownItem('breakdown', 'En panne'),
            _buildStatusDropdownItem('retired', 'Retiré'),
          ],
          onChanged: (value) {
            if (value != null) {
              setState(() {
                _status = value;
              });
            }
          },
        ),
      ],
    );
  }

  DropdownMenuItem<String> _buildStatusDropdownItem(String value, String text) {
    return DropdownMenuItem(
      value: value,
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: AppColors.getMachineStatusColor(value),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(text),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return BlocBuilder<MachineBloc, MachineState>(
      builder: (context, state) {
        final isLoading = state is MachineLoading;

        return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: isLoading ? null : _submitForm,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: isLoading
                ? const LoadingIndicator(color: AppColors.onPrimary)
                : Text(
                    widget.machine == null
                        ? 'Créer la machine'
                        : 'Modifier la machine',
                    style: AppTextStyles.labelLarge.copyWith(
                      color: AppColors.onPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _referenceController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _manufacturerController.dispose();
    _modelController.dispose();
    _serialNumberController.dispose();
    _maintenanceIntervalController.dispose();
    super.dispose();
  }
}
