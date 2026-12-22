// lib/core/theme/lumen_tokens.dart
import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';

/// Design Tokens — mirror the CSS variables of lumen_studio.html.
/// Read them anywhere with:  context.lumen.surface
@immutable
class LumenTokens extends ThemeExtension<LumenTokens> {
  final Color bg;
  final Color surface;
  final Color surfaceAlt;
  final Color border;
  final Color textMain;
  final Color textSharp;
  final Color textMuted;
  final Color badgeBg;
  final Color badgeText;
  final Color danger;
  final Color heroStart;
  final Color heroEnd;

  const LumenTokens({
    required this.bg,
    required this.surface,
    required this.surfaceAlt,
    required this.border,
    required this.textMain,
    required this.textSharp,
    required this.textMuted,
    required this.badgeBg,
    required this.badgeText,
    required this.danger,
    required this.heroStart,
    required this.heroEnd,
  });

  // ===== Light Tokens =====
  static const LumenTokens light = LumenTokens(
    bg: AppColors.background,
    surface: AppColors.surfaceLight,
    surfaceAlt: AppColors.surfaceAltLight,
    border: Color(0x7AB39484), // rgba(179,148,132,0.48)
    textMain: AppColors.textDark,
    textSharp: AppColors.sharpInk,
    textMuted: Color(0xFF8E7568),
    badgeBg: AppColors.secondary,
    badgeText: AppColors.textDark,
    danger: AppColors.dangerLight,
    heroStart: AppColors.primary,
    heroEnd: AppColors.textDark,
  );

  // ===== Dark Tokens =====
  static const LumenTokens dark = LumenTokens(
    bg: AppColors.darkBackground,
    surface: AppColors.darkCard,
    surfaceAlt: AppColors.darkSurfaceAlt,
    border: AppColors.textDark,
    textMain: AppColors.background,
    textSharp: AppColors.background,
    textMuted: AppColors.muted,
    badgeBg: Color(0x29FFE3B3), // apricot 16%
    badgeText: AppColors.secondary,
    danger: Color(0xFFD96C62),
    heroStart: AppColors.textDark,
    heroEnd: Color(0xFF2A211F),
  );

  @override
  LumenTokens copyWith({
    Color? bg,
    Color? surface,
    Color? surfaceAlt,
    Color? border,
    Color? textMain,
    Color? textSharp,
    Color? textMuted,
    Color? badgeBg,
    Color? badgeText,
    Color? danger,
    Color? heroStart,
    Color? heroEnd,
  }) {
    return LumenTokens(
      bg: bg ?? this.bg,
      surface: surface ?? this.surface,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      border: border ?? this.border,
      textMain: textMain ?? this.textMain,
      textSharp: textSharp ?? this.textSharp,
      textMuted: textMuted ?? this.textMuted,
      badgeBg: badgeBg ?? this.badgeBg,
      badgeText: badgeText ?? this.badgeText,
      danger: danger ?? this.danger,
      heroStart: heroStart ?? this.heroStart,
      heroEnd: heroEnd ?? this.heroEnd,
    );
  }

  @override
  LumenTokens lerp(ThemeExtension<LumenTokens>? other, double t) {
    if (other is! LumenTokens) return this;
    return LumenTokens(
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceAlt: Color.lerp(surfaceAlt, other.surfaceAlt, t)!,
      border: Color.lerp(border, other.border, t)!,
      textMain: Color.lerp(textMain, other.textMain, t)!,
      textSharp: Color.lerp(textSharp, other.textSharp, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      badgeBg: Color.lerp(badgeBg, other.badgeBg, t)!,
      badgeText: Color.lerp(badgeText, other.badgeText, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      heroStart: Color.lerp(heroStart, other.heroStart, t)!,
      heroEnd: Color.lerp(heroEnd, other.heroEnd, t)!,
    );
  }
}

/// Shortcut:  context.lumen.surface  instead of
/// `Theme.of(context).extension<LumenTokens>()!.surface`
extension LumenTheme on BuildContext {
  LumenTokens get lumen => Theme.of(this).extension<LumenTokens>()!;
}