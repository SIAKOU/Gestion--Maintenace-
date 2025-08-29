// lib/presentation/widgets/forms/date_picker.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/colors.dart';
import '../../../theme/text_styles.dart';
import 'text_field.dart';

class AppDatePicker extends StatefulWidget {
  final DateTime? initialDate;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final String label;
  final String? hintText;
  final String? errorText;
  final ValueChanged<DateTime> onDateSelected;
  final bool isRequired;
  final TextEditingController? controller;

  const AppDatePicker({
    super.key,
    this.initialDate,
    this.firstDate,
    this.lastDate,
    required this.label,
    this.hintText,
    this.errorText,
    required this.onDateSelected,
    this.isRequired = false,
    this.controller,
  });

  @override
  State<AppDatePicker> createState() => _AppDatePickerState();
}

class _AppDatePickerState extends State<AppDatePicker> {
  late final TextEditingController _internalController;
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _internalController = widget.controller ?? TextEditingController();
    _selectedDate = widget.initialDate;
    _updateControllerText();
  }

  void _updateControllerText() {
    if (_selectedDate != null) {
      _internalController.text = DateFormat('dd/MM/yyyy').format(_selectedDate!);
    } else {
      _internalController.clear();
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime now = DateTime.now();
    final DateTime firstDate = widget.firstDate ?? DateTime(now.year - 100);
    final DateTime lastDate = widget.lastDate ?? DateTime(now.year + 100);

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: firstDate,
      lastDate: lastDate,
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: AppColors.onPrimary,
              surface: AppColors.background,
              onSurface: AppColors.onBackground,
            ),
            dialogBackgroundColor: AppColors.background,
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _updateControllerText();
      });
      widget.onDateSelected(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      controller: _internalController,
      label: widget.label,
      hintText: widget.hintText ?? 'Sélectionner une date',
      errorText: widget.errorText,
      readOnly: true,
      onTap: () => _selectDate(context),
      isRequired: widget.isRequired,
      suffixIcon: IconButton(
        icon: const Icon(Icons.calendar_today, size: 20),
        onPressed: () => _selectDate(context),
      ),
      validator: (value) {
        if (widget.isRequired && (value == null || value.isEmpty)) {
          return 'Ce champ est requis';
        }
        return null;
      },
    );
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _internalController.dispose();
    }
    super.dispose();
  }
}
