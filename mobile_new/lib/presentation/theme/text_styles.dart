// lib/theme/text_styles.dart
import 'package:flutter/material.dart';
import 'colors.dart';

class AppTextStyles {
  // Famille de polices
  static const String fontFamily = 'Inter';
  
  // Tailles de police
  static const double displayLargeSize = 57.0;
  static const double displayMediumSize = 45.0;
  static const double displaySmallSize = 36.0;
  static const double headlineLargeSize = 32.0;
  static const double headlineMediumSize = 28.0;
  static const double headlineSmallSize = 24.0;
  static const double titleLargeSize = 22.0;
  static const double titleMediumSize = 16.0;
  static const double titleSmallSize = 14.0;
  static const double bodyLargeSize = 16.0;
  static const double bodyMediumSize = 14.0;
  static const double bodySmallSize = 12.0;
  static const double labelLargeSize = 14.0;
  static const double labelMediumSize = 12.0;
  static const double labelSmallSize = 11.0;
  
  // Hauteurs de ligne
  static const double displayLineHeight = 1.2;
  static const double headlineLineHeight = 1.3;
  static const double titleLineHeight = 1.4;
  static const double bodyLineHeight = 1.5;
  static const double labelLineHeight = 1.4;
  
  // TextStyles pour l'affichage
  static const TextStyle displayLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: displayLargeSize,
    fontWeight: FontWeight.w700,
    height: displayLineHeight,
    color: AppColors.onBackground,
    letterSpacing: -0.25,
  );
  
  static const TextStyle displayMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: displayMediumSize,
    fontWeight: FontWeight.w700,
    height: displayLineHeight,
    color: AppColors.onBackground,
    letterSpacing: -0.25,
  );
  
  static const TextStyle displaySmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: displaySmallSize,
    fontWeight: FontWeight.w700,
    height: displayLineHeight,
    color: AppColors.onBackground,
    letterSpacing: -0.25,
  );
  
  // TextStyles pour les titres
  static const TextStyle headlineLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: headlineLargeSize,
    fontWeight: FontWeight.w700,
    height: headlineLineHeight,
    color: AppColors.onBackground,
    letterSpacing: -0.25,
  );
  
  static const TextStyle headlineMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: headlineMediumSize,
    fontWeight: FontWeight.w700,
    height: headlineLineHeight,
    color: AppColors.onBackground,
    letterSpacing: -0.25,
  );
  
  static const TextStyle headlineSmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: headlineSmallSize,
    fontWeight: FontWeight.w700,
    height: headlineLineHeight,
    color: AppColors.onBackground,
    letterSpacing: -0.25,
  );
  
  // TextStyles pour les sous-titres
  static const TextStyle titleLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: titleLargeSize,
    fontWeight: FontWeight.w600,
    height: titleLineHeight,
    color: AppColors.onBackground,
  );
  
  static const TextStyle titleMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: titleMediumSize,
    fontWeight: FontWeight.w600,
    height: titleLineHeight,
    color: AppColors.onBackground,
  );
  
  static const TextStyle titleSmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: titleSmallSize,
    fontWeight: FontWeight.w600,
    height: titleLineHeight,
    color: AppColors.onSurface,
  );
  
  // TextStyles pour le corps de texte
  static const TextStyle bodyLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: bodyLargeSize,
    fontWeight: FontWeight.w400,
    height: bodyLineHeight,
    color: AppColors.onSurface,
  );
  
  static const TextStyle bodyMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: bodyMediumSize,
    fontWeight: FontWeight.w400,
    height: bodyLineHeight,
    color: AppColors.onSurface,
  );
  
  static const TextStyle bodySmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: bodySmallSize,
    fontWeight: FontWeight.w400,
    height: bodyLineHeight,
    color: AppColors.gray600,
  );
  
  // TextStyles pour les labels
  static const TextStyle labelLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: labelLargeSize,
    fontWeight: FontWeight.w500,
    height: labelLineHeight,
    color: AppColors.onSurface,
  );
  
  static const TextStyle labelMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: labelMediumSize,
    fontWeight: FontWeight.w500,
    height: labelLineHeight,
    color: AppColors.onSurface,
  );
  
  static const TextStyle labelSmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: labelSmallSize,
    fontWeight: FontWeight.w500,
    height: labelLineHeight,
    color: AppColors.gray600,
  );
  
  // TextStyles pour les boutons
  static const TextStyle buttonLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: bodyLargeSize,
    fontWeight: FontWeight.w600,
    height: bodyLineHeight,
    color: AppColors.onPrimary,
  );
  
  static const TextStyle buttonMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: bodyMediumSize,
    fontWeight: FontWeight.w600,
    height: bodyLineHeight,
    color: AppColors.onPrimary,
  );
  
  static const TextStyle buttonSmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: bodySmallSize,
    fontWeight: FontWeight.w600,
    height: bodyLineHeight,
    color: AppColors.onPrimary,
  );
  
  // TextStyles spéciaux pour l'application
  static const TextStyle cardTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: titleMediumSize,
    fontWeight: FontWeight.w600,
    height: titleLineHeight,
    color: AppColors.onBackground,
  );
  
  static const TextStyle cardSubtitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: bodySmallSize,
    fontWeight: FontWeight.w400,
    height: bodyLineHeight,
    color: AppColors.gray600,
  );
  
  static const TextStyle statusBadge = TextStyle(
    fontFamily: fontFamily,
    fontSize: labelSmallSize,
    fontWeight: FontWeight.w600,
    height: labelLineHeight,
    color: AppColors.white,
  );
  
  static const TextStyle chipLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: labelSmallSize,
    fontWeight: FontWeight.w500,
    height: labelLineHeight,
    color: AppColors.onSurface,
  );
  
  // Méthode utilitaire pour créer un texte avec éllipse en cas de débordement
  static TextStyle ellipsisStyle(TextStyle baseStyle) {
    return baseStyle.copyWith(
      overflow: TextOverflow.ellipsis,
    );
  }
  
  // Méthode utilitaire pour créer un texte avec un nombre maximum de lignes
  static TextStyle maxLinesStyle(TextStyle baseStyle, int maxLines) {
    return baseStyle.copyWith(
      overflow: TextOverflow.ellipsis,
    );
  }
}
