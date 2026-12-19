import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Token warna semantik resmi Anduk — Palet C: Sand & Warm Ink (Spacious Cozy Editorial).
@immutable
class CozyTokens extends ThemeExtension<CozyTokens> {
  const CozyTokens({
    required this.canvas,
    required this.card,
    required this.subtle,
    required this.border,
    required this.textPrimary,
    required this.textMuted,
    required this.primary,
    required this.onPrimary,
    required this.accent,
    required this.accentSoft,
    required this.sage,
    required this.sageSoft,
    required this.ochre,
    required this.ochreSoft,
    required this.teal,
    required this.tealSoft,
    required this.rose,
    required this.roseSoft,
    required this.danger,
    required this.dangerSoft,
  });

  final Color canvas;
  final Color card;
  final Color subtle;
  final Color border;
  final Color textPrimary;
  final Color textMuted;
  final Color primary;
  final Color onPrimary;
  final Color accent;
  final Color accentSoft;
  final Color sage;
  final Color sageSoft;
  final Color ochre;
  final Color ochreSoft;
  final Color teal;
  final Color tealSoft;
  final Color rose;
  final Color roseSoft;
  final Color danger;
  final Color dangerSoft;

  // Alias semantik agar seluruh komponen UI tetap konsisten & mudah dibaca.
  Color get surface => card;
  Color get surfaceMuted => subtle;
  Color get textSecondary => textMuted;
  Color get textTertiary => textMuted.withValues(alpha: 0.72);
  Color get success => sage;
  Color get successSoft => sageSoft;
  Color get warning => ochre;
  Color get warningSoft => ochreSoft;

  static const CozyTokens light = CozyTokens(
    canvas: Color(0xFFF8F6F2),
    card: Color(0xFFFFFFFF),
    subtle: Color(0xFFF1EEE8),
    border: Color(0xFFEAE6DF),
    textPrimary: Color(0xFF232425),
    textMuted: Color(0xFF767470),
    primary: Color(0xFF2F3336),
    onPrimary: Color(0xFFFFFFFF),
    accent: Color(0xFFB85D43),
    accentSoft: Color(0xFFF7ECE8),
    sage: Color(0xFF4C6E58),
    sageSoft: Color(0xFFEAF1EC),
    ochre: Color(0xFFA66E2A),
    ochreSoft: Color(0xFFF8F0E4),
    teal: Color(0xFF42687C),
    tealSoft: Color(0xFFE8F0F4),
    rose: Color(0xFFA15867),
    roseSoft: Color(0xFFF6ECEE),
    danger: Color(0xFFA83E3B),
    dangerSoft: Color(0xFFF8E9E8),
  );

  static const CozyTokens dark = CozyTokens(
    canvas: Color(0xFF161615),
    card: Color(0xFF20201E),
    subtle: Color(0xFF292826),
    border: Color(0xFF32312E),
    textPrimary: Color(0xFFEFECE6),
    textMuted: Color(0xFF9A9892),
    primary: Color(0xFFEAE6DF),
    onPrimary: Color(0xFF181817),
    accent: Color(0xFFE08A70),
    accentSoft: Color(0xFF38251F),
    sage: Color(0xFF8DB89B),
    sageSoft: Color(0xFF213026),
    ochre: Color(0xFFE2B06D),
    ochreSoft: Color(0xFF352B1D),
    teal: Color(0xFF87B5CB),
    tealSoft: Color(0xFF1F2C33),
    rose: Color(0xFFDC95A4),
    roseSoft: Color(0xFF342226),
    danger: Color(0xFFE48986),
    dangerSoft: Color(0xFF372120),
  );

  @override
  CozyTokens copyWith({
    Color? canvas,
    Color? card,
    Color? subtle,
    Color? border,
    Color? textPrimary,
    Color? textMuted,
    Color? primary,
    Color? onPrimary,
    Color? accent,
    Color? accentSoft,
    Color? sage,
    Color? sageSoft,
    Color? ochre,
    Color? ochreSoft,
    Color? teal,
    Color? tealSoft,
    Color? rose,
    Color? roseSoft,
    Color? danger,
    Color? dangerSoft,
  }) {
    return CozyTokens(
      canvas: canvas ?? this.canvas,
      card: card ?? this.card,
      subtle: subtle ?? this.subtle,
      border: border ?? this.border,
      textPrimary: textPrimary ?? this.textPrimary,
      textMuted: textMuted ?? this.textMuted,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      sage: sage ?? this.sage,
      sageSoft: sageSoft ?? this.sageSoft,
      ochre: ochre ?? this.ochre,
      ochreSoft: ochreSoft ?? this.ochreSoft,
      teal: teal ?? this.teal,
      tealSoft: tealSoft ?? this.tealSoft,
      rose: rose ?? this.rose,
      roseSoft: roseSoft ?? this.roseSoft,
      danger: danger ?? this.danger,
      dangerSoft: dangerSoft ?? this.dangerSoft,
    );
  }

  @override
  CozyTokens lerp(ThemeExtension<CozyTokens>? other, double t) {
    if (other is! CozyTokens) return this;
    return CozyTokens(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      card: Color.lerp(card, other.card, t)!,
      subtle: Color.lerp(subtle, other.subtle, t)!,
      border: Color.lerp(border, other.border, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      sage: Color.lerp(sage, other.sage, t)!,
      sageSoft: Color.lerp(sageSoft, other.sageSoft, t)!,
      ochre: Color.lerp(ochre, other.ochre, t)!,
      ochreSoft: Color.lerp(ochreSoft, other.ochreSoft, t)!,
      teal: Color.lerp(teal, other.teal, t)!,
      tealSoft: Color.lerp(tealSoft, other.tealSoft, t)!,
      rose: Color.lerp(rose, other.rose, t)!,
      roseSoft: Color.lerp(roseSoft, other.roseSoft, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerSoft: Color.lerp(dangerSoft, other.dangerSoft, t)!,
    );
  }
}

extension CozyContextExtension on BuildContext {
  CozyTokens get cozy =>
      Theme.of(this).extension<CozyTokens>() ?? CozyTokens.light;
}

class AppTheme {
  AppTheme._();

  /// Gaya teks tabular monospace untuk NIK, No. KK, Nomor Surat, dan angka presisi.
  static TextStyle monoStyle(
    BuildContext context, {
    double fontSize = 13,
    FontWeight fontWeight = FontWeight.w500,
    Color? color,
  }) {
    final c = color ?? context.cozy.textMuted;
    return GoogleFonts.jetBrainsMono(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: c,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  static ThemeData light() => _build(Brightness.light, CozyTokens.light);
  static ThemeData dark() => _build(Brightness.dark, CozyTokens.dark);

  static ThemeData _build(Brightness brightness, CozyTokens tokens) {
    final sansStyle = GoogleFonts.plusJakartaSans();
    final rawText = brightness == Brightness.light
        ? ThemeData.light().textTheme
        : ThemeData.dark().textTheme;
    final baseText = rawText
        .apply(
          fontFamily: sansStyle.fontFamily,
          fontFamilyFallback: sansStyle.fontFamilyFallback,
          bodyColor: tokens.textPrimary,
          displayColor: tokens.textPrimary,
        )
        .copyWith(
          displayLarge: sansStyle.copyWith(
            fontSize: 36,
            fontWeight: FontWeight.w700,
            color: tokens.textPrimary,
            letterSpacing: -1.0,
            height: 1.1,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
          headlineMedium: sansStyle.copyWith(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: tokens.textPrimary,
            letterSpacing: -0.5,
            height: 1.2,
          ),
          titleLarge: sansStyle.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: tokens.textPrimary,
            letterSpacing: -0.4,
            height: 1.25,
          ),
          titleMedium: sansStyle.copyWith(
            fontSize: 15.5,
            fontWeight: FontWeight.w600,
            color: tokens.textPrimary,
            height: 1.25,
          ),
          bodyLarge: sansStyle.copyWith(
            fontSize: 14.5,
            fontWeight: FontWeight.w500,
            color: tokens.textPrimary,
            height: 1.4,
          ),
          bodyMedium: sansStyle.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: tokens.textPrimary,
            height: 1.45,
          ),
          bodySmall: sansStyle.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: tokens.textMuted,
            height: 1.38,
          ),
          labelMedium: sansStyle.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: tokens.textMuted,
            letterSpacing: 0.7,
          ),
        );

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: tokens.primary,
      onPrimary: tokens.onPrimary,
      secondary: tokens.accent,
      onSecondary: Colors.white,
      error: tokens.danger,
      onError: Colors.white,
      surface: tokens.card,
      onSurface: tokens.textPrimary,
      surfaceContainerHighest: tokens.subtle,
      outline: tokens.border,
      outlineVariant: tokens.border,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: tokens.canvas,
      textTheme: baseText,
      extensions: [tokens],
      dividerTheme: DividerThemeData(
        color: tokens.border,
        thickness: 1,
        space: 1,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: tokens.canvas,
        foregroundColor: tokens.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: 20,
        actionsPadding: const EdgeInsets.only(right: 16),
        titleTextStyle: baseText.titleLarge?.copyWith(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: tokens.textPrimary,
          letterSpacing: -0.4,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: tokens.card,
        surfaceTintColor: Colors.transparent,
        indicatorColor: tokens.accentSoft,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final active = states.contains(WidgetState.selected);
          return baseText.bodySmall?.copyWith(
            fontSize: 11.5,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            color: active ? tokens.accent : tokens.textMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final active = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 22,
            color: active ? tokens.accent : tokens.textMuted,
          );
        }),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: tokens.card,
        selectedColor: tokens.accentSoft,
        disabledColor: tokens.subtle,
        surfaceTintColor: Colors.transparent,
        side: BorderSide(color: tokens.border, width: 1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(100),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        labelStyle: baseText.bodySmall?.copyWith(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: tokens.textPrimary,
        ),
        secondaryLabelStyle: baseText.bodySmall?.copyWith(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: tokens.accent,
        ),
        checkmarkColor: tokens.accent,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: tokens.subtle,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: baseText.bodyMedium?.copyWith(color: tokens.textMuted),
        labelStyle: baseText.bodyMedium?.copyWith(color: tokens.textMuted),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: tokens.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: tokens.danger, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: tokens.danger, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: tokens.primary,
          foregroundColor: tokens.onPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: baseText.labelLarge?.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: tokens.textPrimary,
          side: BorderSide(color: tokens.border),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: baseText.labelLarge?.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: tokens.card,
        surfaceTintColor: Colors.transparent,
        clipBehavior: Clip.antiAlias,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: tokens.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: tokens.card,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: tokens.subtle,
        headerForegroundColor: tokens.textPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        dayForegroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return Colors.white;
          if (states.contains(WidgetState.disabled)) return tokens.textTertiary;
          return tokens.textPrimary;
        }),
        dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return tokens.accent;
          return Colors.transparent;
        }),
        todayForegroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return Colors.white;
          return tokens.accent;
        }),
        todayBorder: BorderSide(color: tokens.accent, width: 1.2),
        yearForegroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return Colors.white;
          return tokens.textPrimary;
        }),
        yearBackgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return tokens.accent;
          return Colors.transparent;
        }),
        dividerColor: tokens.border,
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: tokens.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        dialBackgroundColor: tokens.subtle,
        dialHandColor: tokens.accent,
        dialTextColor: WidgetStateColor.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return Colors.white;
          return tokens.textPrimary;
        }),
        hourMinuteColor: WidgetStateColor.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return tokens.accentSoft;
          return tokens.subtle;
        }),
        hourMinuteTextColor: WidgetStateColor.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return tokens.accent;
          return tokens.textPrimary;
        }),
        hourMinuteShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        dayPeriodColor: WidgetStateColor.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return tokens.accentSoft;
          return tokens.subtle;
        }),
        dayPeriodTextColor: WidgetStateColor.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return tokens.accent;
          return tokens.textMuted;
        }),
        dayPeriodBorderSide: BorderSide(color: tokens.border, width: 1),
        dayPeriodShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        entryModeIconColor: tokens.textMuted,
        helpTextStyle: baseText.labelMedium,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: tokens.card,
        surfaceTintColor: Colors.transparent,
        elevation: 6,
        shadowColor: Colors.black.withValues(alpha: 0.12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: tokens.border, width: 1),
        ),
        textStyle: baseText.bodyMedium,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: tokens.primary,
        contentTextStyle: baseText.bodyMedium?.copyWith(color: tokens.onPrimary),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }
}
