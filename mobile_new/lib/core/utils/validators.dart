// lib/core/utils/validators.dart

/// Classe utilitaire pour la validation des données
class Validators {
  /// Valide une adresse email
  static String? email(String? value) {
    if (value == null || value.isEmpty) {
      return 'L\'email est requis';
    }

    final emailRegex = RegExp(
      r'^[a-zA-Z0-9.!#$%&’*+/=?^_`{|}~-]+@[a-zA-Z0-9-]+(?:\.[a-zA-Z0-9-]+)*$',
    );

    if (!emailRegex.hasMatch(value)) {
      return 'Veuillez entrer une adresse email valide';
    }

    return null;
  }

  /// Valide un mot de passe
  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Le mot de passe est requis';
    }

    if (value.length < 8) {
      return 'Le mot de passe doit contenir au moins 8 caractères';
    }

    if (!value.contains(RegExp(r'[A-Z]'))) {
      return 'Le mot de passe doit contenir au moins une majuscule';
    }

    if (!value.contains(RegExp(r'[a-z]'))) {
      return 'Le mot de passe doit contenir au moins une minuscule';
    }

    if (!value.contains(RegExp(r'[0-9]'))) {
      return 'Le mot de passe doit contenir au moins un chiffre';
    }

    if (!value.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) {
      return 'Le mot de passe doit contenir au moins un caractère spécial';
    }

    return null;
  }

  /// Valide un champ requis
  static String? requiredField(String? value, [String? fieldName]) {
    if (value == null || value.isEmpty) {
      return fieldName != null 
          ? '$fieldName est requis' 
          : 'Ce champ est requis';
    }
    return null;
  }

  /// Valide un numéro de téléphone
  static String? phoneNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'Le numéro de téléphone est requis';
    }

    final phoneRegex = RegExp(r'^[+]*[(]{0,1}[0-9]{1,4}[)]{0,1}[-\s\./0-9]*$');

    if (!phoneRegex.hasMatch(value)) {
      return 'Veuillez entrer un numéro de téléphone valide';
    }

    return null;
  }

  /// Valide une longueur minimale
  static String? minLength(String? value, int minLength, [String? fieldName]) {
    if (value == null || value.length < minLength) {
      return fieldName != null
          ? '$fieldName doit contenir au moins $minLength caractères'
          : 'Doit contenir au moins $minLength caractères';
    }
    return null;
  }

  /// Valide une longueur maximale
  static String? maxLength(String? value, int maxLength, [String? fieldName]) {
    if (value != null && value.length > maxLength) {
      return fieldName != null
          ? '$fieldName ne doit pas dépasser $maxLength caractères'
          : 'Ne doit pas dépasser $maxLength caractères';
    }
    return null;
  }

  /// Valide une correspondance entre deux valeurs
  static String? match(String? value, String? valueToMatch, String errorMessage) {
    if (value != valueToMatch) {
      return errorMessage;
    }
    return null;
  }

  /// Valide une date
  static String? date(String? value) {
    if (value == null || value.isEmpty) {
      return 'La date est requise';
    }

    try {
      DateTime.parse(value);
      return null;
    } catch (e) {
      return 'Veuillez entrer une date valide';
    }
  }

  /// Valide un nombre
  static String? number(String? value) {
    if (value == null || value.isEmpty) {
      return 'La valeur est requise';
    }

    if (double.tryParse(value) == null) {
      return 'Veuillez entrer un nombre valide';
    }

    return null;
  }

  /// Valide un nombre positif
  static String? positiveNumber(String? value) {
    final numberError = number(value);
    if (numberError != null) {
      return numberError;
    }

    if (double.parse(value!) <= 0) {
      return 'Veuillez entrer un nombre positif';
    }

    return null;
  }

  /// Valide une URL
  static String? url(String? value) {
    if (value == null || value.isEmpty) {
      return 'L\'URL est requise';
    }

    final urlRegex = RegExp(
      r'^(https?|ftp):\/\/[^\s/$.?#].[^\s]*$',
      caseSensitive: false,
    );

    if (!urlRegex.hasMatch(value)) {
      return 'Veuillez entrer une URL valide';
    }

    return null;
  }

  /// Valide une référence de machine
  static String? machineReference(String? value) {
    if (value == null || value.isEmpty) {
      return 'La référence est requise';
    }

    final refRegex = RegExp(r'^[A-Z0-9\-_]+$');

    if (!refRegex.hasMatch(value)) {
      return 'La référence ne doit contenir que des lettres majuscules, chiffres, tirets et underscores';
    }

    return null;
  }

  /// Valide un code de série
  static String? serialNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'Le numéro de série est requis';
    }

    if (value.length < 5) {
      return 'Le numéro de série doit contenir au moins 5 caractères';
    }

    return null;
  }

  /// Combine plusieurs validateurs
  static String? combine(List<String? Function()> validators) {
    for (final validator in validators) {
      final result = validator();
      if (result != null) {
        return result;
      }
    }
    return null;
  }
}
