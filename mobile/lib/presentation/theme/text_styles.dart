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
  static TextStyle displayLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: displayLargeSize,
    fontWeight: FontWeight.w700,
    height: displayLineHeight,
    color: AppColors.onBackground,
    letterSpacing: -0.25,
  );
  
  static TextStyle displayMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: displayMediumSize,
    fontWeight: FontWeight.w700,
    height: displayLineHeight,
    color: AppColors.onBackground,
    letterSpacing: -0.25,
  );
  
  static TextStyle displaySmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: displaySmallSize,
    fontWeight: FontWeight.w700,
    height: displayLineHeight,
    color: AppColors.onBackground,
    letterSpacing: -0.25,
  );
  
  // TextStyles pour les titres
  static TextStyle headlineLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: headlineLargeSize,
    fontWeight: FontWeight.w700,
    height: headlineLineHeight,
    color: AppColors.onBackground,
    letterSpacing: -0.25,
  );
  
  static TextStyle headlineMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: headlineMediumSize,
    fontWeight: FontWeight.w700,
    height: headlineLineHeight,
    color: AppColors.onBackground,
    letterSpacing: -0.25,
  );
  
  static TextStyle headlineSmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: headlineSmallSize,
    fontWeight: FontWeight.w700,
    height: headlineLineHeight,
    color: AppColors.onBackground,
    letterSpacing: -0.25,
  );
  
  // TextStyles pour les sous-titres
  static TextStyle titleLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: titleLargeSize,
    fontWeight: FontWeight.w600,
    height: titleLineHeight,
    color: AppColors.onBackground,
  );
  
  static TextStyle titleMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: titleMediumSize,
    fontWeight: FontWeight.w600,
    height: titleLineHeight,
    color: AppColors.onBackground,
  );
  
  static TextStyle titleSmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: titleSmallSize,
    fontWeight: FontWeight.w600,
    height: titleLineHeight,
    color: AppColors.onSurface,
  );
  
  // TextStyles pour le corps de texte
  static TextStyle bodyLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: bodyLargeSize,
    fontWeight: FontWeight.w400,
    height: bodyLineHeight,
    color: AppColors.onSurface,
  );
  
  static TextStyle bodyMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: bodyMediumSize,
    fontWeight: FontWeight.w400,
    height: bodyLineHeight,
    color: AppColors.onSurface,
  );
  
  static TextStyle bodySmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: bodySmallSize,
    fontWeight: FontWeight.w400,
    height: bodyLineHeight,
    color: AppColors.gray600,
  );
  
  // TextStyles pour les labels
  static TextStyle labelLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: labelLargeSize,
    fontWeight: FontWeight.w500,
    height: labelLineHeight,
    color: AppColors.onSurface,
  );
  
  static TextStyle labelMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: labelMediumSize,
    fontWeight: FontWeight.w500,
    height: labelLineHeight,
    color: AppColors.onSurface,
  );
  
  static TextStyle labelSmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: labelSmallSize,
    fontWeight: FontWeight.w500,
    height: labelLineHeight,
    color: AppColors.gray600,
  );
  
  // TextStyles pour les boutons
  static TextStyle buttonLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: bodyLargeSize,
    fontWeight: FontWeight.w600,
    height: bodyLineHeight,
    color: AppColors.onPrimary,
  );
  
  static TextStyle buttonMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: bodyMediumSize,
    fontWeight: FontWeight.w600,
    height: bodyLineHeight,
    color: AppColors.onPrimary,
  );
  
  static TextStyle buttonSmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: bodySmallSize,
    fontWeight: FontWeight.w600,
    height: bodyLineHeight,
    color: AppColors.onPrimary,
  );
  
  // TextStyles spéciaux pour l'application
  static TextStyle cardTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: titleMediumSize,
    fontWeight: FontWeight.w600,
    height: titleLineHeight,
    color: AppColors.onBackground,
  );
  
  static TextStyle cardSubtitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: bodySmallSize,
    fontWeight: FontWeight.w400,
    height: bodyLineHeight,
    color: AppColors.gray600,
  );
  
  static TextStyle statusBadge = TextStyle(
    fontFamily: fontFamily,
    fontSize: labelSmallSize,
    fontWeight: FontWeight.w600,
    height: labelLineHeight,
    color: AppColors.white,
  );
  
  static TextStyle chipLabel = TextStyle(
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
