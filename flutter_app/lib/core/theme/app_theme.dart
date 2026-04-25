import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTheme {
  static ThemeData get light => _build(false);
  static ThemeData get dark  => _build(true);

  static ThemeData _build(bool isDark) {
    final bg      = isDark ? AppColors.darkBackground  : AppColors.background;
    final surface = isDark ? AppColors.darkSurface      : AppColors.surface;
    final border  = isDark ? AppColors.darkBorder       : AppColors.border;
    final txt1    = isDark ? AppColors.darkTextPrimary  : AppColors.textPrimary;
    final txt2    = isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    return ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: bg,
      colorScheme: ColorScheme(
        brightness:    isDark ? Brightness.dark : Brightness.light,
        primary:       AppColors.brightBlue,
        onPrimary:     Colors.white,
        secondary:     AppColors.accentBlue,
        onSecondary:   Colors.white,
        surface:       surface,
        onSurface:     txt1,
        error:         AppColors.loss,
        onError:       Colors.white,
      ),
      fontFamily: 'Inter',
      textTheme: TextTheme(
        displayLarge:  TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: txt1),
        displayMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: txt1),
        headlineLarge: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: txt1),
        headlineMedium:TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: txt1),
        titleLarge:    TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: txt1),
        titleMedium:   TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: txt1),
        titleSmall:    TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: txt1),
        bodyLarge:     TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: txt1),
        bodyMedium:    TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: txt2),
        bodySmall:     TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: txt2),
        labelLarge:    TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.brightBlue),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        foregroundColor: txt1,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: txt1),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: border, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? AppColors.darkSurfaceAlt : AppColors.surfaceAlt,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.brightBlue, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.loss),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        labelStyle: TextStyle(color: txt2),
        hintStyle: TextStyle(color: isDark ? AppColors.darkTextSecondary : AppColors.textHint),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.brightBlue,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.brightBlue,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          side: const BorderSide(color: AppColors.brightBlue),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: AppColors.brightBlue,
        unselectedItemColor: txt2,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        selectedLabelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
        unselectedLabelStyle: const TextStyle(fontSize: 11),
      ),
      dividerTheme: DividerThemeData(color: border, thickness: 1, space: 0),
      extensions: [
        AppThemeExtension(
          profit: AppColors.profit,
          profitLight: AppColors.profitLight,
          loss: AppColors.loss,
          lossLight: AppColors.lossLight,
          warning: AppColors.warning,
          warningLight: AppColors.warningLight,
          cardBorder: border,
          surfaceAlt: isDark ? AppColors.darkSurfaceAlt : AppColors.surfaceAlt,
        ),
      ],
    );
  }
}

class AppThemeExtension extends ThemeExtension<AppThemeExtension> {
  final Color profit;
  final Color profitLight;
  final Color loss;
  final Color lossLight;
  final Color warning;
  final Color warningLight;
  final Color cardBorder;
  final Color surfaceAlt;

  const AppThemeExtension({
    required this.profit,
    required this.profitLight,
    required this.loss,
    required this.lossLight,
    required this.warning,
    required this.warningLight,
    required this.cardBorder,
    required this.surfaceAlt,
  });

  @override
  AppThemeExtension copyWith({Color? profit, Color? profitLight, Color? loss,
      Color? lossLight, Color? warning, Color? warningLight,
      Color? cardBorder, Color? surfaceAlt}) {
    return AppThemeExtension(
      profit: profit ?? this.profit,
      profitLight: profitLight ?? this.profitLight,
      loss: loss ?? this.loss,
      lossLight: lossLight ?? this.lossLight,
      warning: warning ?? this.warning,
      warningLight: warningLight ?? this.warningLight,
      cardBorder: cardBorder ?? this.cardBorder,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
    );
  }

  @override
  AppThemeExtension lerp(AppThemeExtension? other, double t) {
    if (other == null) return this;
    return AppThemeExtension(
      profit: Color.lerp(profit, other.profit, t)!,
      profitLight: Color.lerp(profitLight, other.profitLight, t)!,
      loss: Color.lerp(loss, other.loss, t)!,
      lossLight: Color.lerp(lossLight, other.lossLight, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningLight: Color.lerp(warningLight, other.warningLight, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      surfaceAlt: Color.lerp(surfaceAlt, other.surfaceAlt, t)!,
    );
  }
}

extension ThemeX on BuildContext {
  AppThemeExtension get appColors => Theme.of(this).extension<AppThemeExtension>()!;
  ThemeData get theme => Theme.of(this);
  TextTheme get textTheme => Theme.of(this).textTheme;
}
