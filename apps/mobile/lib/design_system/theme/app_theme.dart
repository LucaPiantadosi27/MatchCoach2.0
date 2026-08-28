import 'package:flutter/material.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_typography.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_radius.dart';

class AppTheme {
  static ThemeData dark() {
    final base = ThemeData.dark(useMaterial3: true);

    final colorScheme = const ColorScheme.dark(
      brightness: Brightness.dark,
      surface: AppColors.backgroundBase,
      primary: AppColors.brandPrimary,
      onPrimary: AppColors.textOnBrand,
      secondary: AppColors.brandSecondary,
      onSecondary: AppColors.textPrimary,
      error: AppColors.stateError,
      onError: AppColors.textPrimary,
      surfaceContainerHighest: AppColors.backgroundSurface,
      onSurface: AppColors.textPrimary,
      onSurfaceVariant: AppColors.textSecondary,
      outline: AppColors.borderBrand,
    );

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.backgroundBase,
      colorScheme: colorScheme,
      textTheme: _textTheme,
      appBarTheme: _appBarTheme,
      cardTheme: _cardTheme,
      inputDecorationTheme: _inputDecorationTheme,
      elevatedButtonTheme: _elevatedButtonTheme,
      filledButtonTheme: _filledButtonTheme,
      textButtonTheme: _textButtonTheme,
      iconTheme: _iconTheme,
      bottomNavigationBarTheme: _bottomNavTheme,
      snackBarTheme: _snackBarTheme,
      dividerTheme: _dividerTheme,
      sliderTheme: _sliderTheme,
    );
  }

  static const TextTheme _textTheme = TextTheme(
    displayLarge: AppTypography.display,
    headlineLarge: AppTypography.headline,
    titleLarge: AppTypography.title,
    bodyLarge: AppTypography.body,
    bodyMedium: AppTypography.body,
    bodySmall: AppTypography.caption,
    labelSmall: AppTypography.label,
  );

  static const AppBarTheme _appBarTheme = AppBarTheme(
    backgroundColor: AppColors.backgroundBase,
    foregroundColor: AppColors.textPrimary,
    elevation: 0,
    centerTitle: false,
    titleTextStyle: AppTypography.headline,
  );

  static final CardThemeData _cardTheme = CardThemeData(
    color: AppColors.backgroundSurface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.lg),
    ),
    margin: EdgeInsets.zero,
  );

  static final InputDecorationTheme _inputDecorationTheme = InputDecorationTheme(
    filled: true,
    fillColor: AppColors.backgroundSurface,
    hintStyle: AppTypography.body.copyWith(
      color: AppColors.textSecondary,
    ),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: const BorderSide(color: AppColors.borderBrand),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: const BorderSide(color: AppColors.borderBrand),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: const BorderSide(color: AppColors.brandPrimary, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: const BorderSide(color: AppColors.stateError),
    ),
    contentPadding: const EdgeInsets.all(AppSpacing.md),
  );

  static final ElevatedButtonThemeData _elevatedButtonTheme = ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.brandPrimary,
      foregroundColor: AppColors.textOnBrand,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      textStyle: AppTypography.bodyStrong,
    ),
  );

  static final FilledButtonThemeData _filledButtonTheme = FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: AppColors.brandSecondary,
      foregroundColor: AppColors.textPrimary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      textStyle: AppTypography.bodyStrong,
    ),
  );

  static final TextButtonThemeData _textButtonTheme = TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: AppColors.brandPrimary,
      textStyle: AppTypography.bodyStrong,
    ),
  );

  static const IconThemeData _iconTheme = IconThemeData(
    color: AppColors.textPrimary,
    size: 24,
  );

  static const BottomNavigationBarThemeData _bottomNavTheme = BottomNavigationBarThemeData(
    backgroundColor: AppColors.backgroundBase,
    selectedItemColor: AppColors.brandPrimary,
    unselectedItemColor: AppColors.textSecondary,
    type: BottomNavigationBarType.fixed,
    elevation: 0,
  );

  static const SnackBarThemeData _snackBarTheme = SnackBarThemeData(
    backgroundColor: AppColors.backgroundSurfaceElevated,
    contentTextStyle: AppTypography.body,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
    ),
    behavior: SnackBarBehavior.floating,
  );

  static const DividerThemeData _dividerTheme = DividerThemeData(
    color: Colors.white10,
    thickness: 1,
    space: AppSpacing.lg,
  );

  static const SliderThemeData _sliderTheme = SliderThemeData(
    activeTrackColor: AppColors.brandPrimary,
    inactiveTrackColor: AppColors.brandSecondary,
    thumbColor: AppColors.brandPrimary,
    overlayColor: Colors.transparent,
  );
}
