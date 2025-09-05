// lib/core/utils/date_formatter.dart

import 'package:intl/intl.dart';

/// Classe utilitaire pour le formatage des dates
class DateFormatter {
  /// Formatteur pour les dates complètes (ex: 15 janvier 2024)
  static final DateFormat fullDateFormatter = DateFormat('dd MMMM yyyy', 'fr_FR');

  /// Formatteur pour les dates courtes (ex: 15/01/2024)
  static final DateFormat shortDateFormatter = DateFormat('dd/MM/yyyy', 'fr_FR');

  /// Formatteur pour les dates et heures (ex: 15/01/2024 14:30)
  static final DateFormat dateTimeFormatter = DateFormat('dd/MM/yyyy HH:mm', 'fr_FR');

  /// Formatteur pour les heures (ex: 14:30)
  static final DateFormat timeFormatter = DateFormat('HH:mm', 'fr_FR');

  /// Formatteur pour les dates relatives (ex: il y a 2 heures)
  static String relativeDate(DateTime date, {DateTime? from}) {
    final now = from ?? DateTime.now();
    final difference = now.difference(date);

    if (difference.inSeconds < 60) {
      return 'à l\'instant';
    } else if (difference.inMinutes < 60) {
      return 'il y a ${difference.inMinutes} min';
    } else if (difference.inHours < 24) {
      return 'il y a ${difference.inHours} h';
    } else if (difference.inDays < 7) {
      return 'il y a ${difference.inDays} j';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return 'il y a $weeks sem';
    } else if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return 'il y a $months mois';
    } else {
      final years = (difference.inDays / 365).floor();
      return 'il y a $years ans';
    }
  }

  /// Formate une date complète (ex: Lundi 15 janvier 2024)
  static String formatFullDate(DateTime date) {
    return DateFormat('EEEE dd MMMM yyyy', 'fr_FR').format(date);
  }

  /// Formate une date pour l'API (ex: 2024-01-15)
  static String formatApiDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  /// Formate une date et heure pour l'API (ex: 2024-01-15T14:30:00Z)
  static String formatApiDateTime(DateTime date) {
    return DateFormat("yyyy-MM-dd'T'HH:mm:ss'Z'").format(date.toUtc());
  }

  /// Parse une date depuis l'API
  static DateTime parseApiDate(String dateString) {
    return DateTime.parse(dateString).toLocal();
  }

  /// Formate une durée en minutes en format lisible (ex: 2h 30min)
  static String formatDuration(int totalMinutes) {
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;

    if (hours > 0 && minutes > 0) {
      return '${hours}h ${minutes}min';
    } else if (hours > 0) {
      return '${hours}h';
    } else {
      return '${minutes}min';
    }
  }

  /// Formate une période entre deux dates
  static String formatDateRange(DateTime start, DateTime end) {
    if (start.year == end.year && start.month == end.month && start.day == end.day) {
      return '${shortDateFormatter.format(start)} ${timeFormatter.format(start)} - ${timeFormatter.format(end)}';
    } else {
      return '${dateTimeFormatter.format(start)} - ${dateTimeFormatter.format(end)}';
    }
  }

  /// Vérifie si une date est aujourd'hui
  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return now.year == date.year && now.month == date.month && now.day == date.day;
  }

  /// Vérifie si une date est cette semaine
  static bool isThisWeek(DateTime date) {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final endOfWeek = startOfWeek.add(const Duration(days: 6));
    
    return date.isAfter(startOfWeek) && date.isBefore(endOfWeek);
  }

  /// Vérifie si une date est ce mois-ci
  static bool isThisMonth(DateTime date) {
    final now = DateTime.now();
    return now.year == date.year && now.month == date.month;
  }

  /// Obtient le début du jour
  static DateTime startOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  /// Obtient la fin du jour
  static DateTime endOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day, 23, 59, 59, 999);
  }

  /// Obtient le début de la semaine
  static DateTime startOfWeek(DateTime date) {
    return date.subtract(Duration(days: date.weekday - 1));
  }

  /// Obtient la fin de la semaine
  static DateTime endOfWeek(DateTime date) {
    return date.add(Duration(days: DateTime.daysPerWeek - date.weekday));
  }

  /// Calcule l'âge à partir d'une date de naissance
  static int calculateAge(DateTime birthDate) {
    final now = DateTime.now();
    int age = now.year - birthDate.year;
    
    if (now.month < birthDate.month || 
        (now.month == birthDate.month && now.day < birthDate.day)) {
      age--;
    }
    
    return age;
  }
}
