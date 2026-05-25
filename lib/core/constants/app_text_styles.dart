import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTextStyles {
  // Font families
  static const String fontFamilyPoppins = 'Poppins';
  static const String fontFamilyInter = 'Inter';

  // Headline Large: 32px, Bold, Poppins
  static TextStyle headlineLarge(BuildContext context) {
    return GoogleFonts.poppins(
      fontSize: 32,
      fontWeight: FontWeight.bold,
      color: Theme.of(context).textTheme.headlineLarge?.color,
    );
  }

  // Headline Medium: 24px, SemiBold, Poppins
  static TextStyle headlineMedium(BuildContext context) {
    return GoogleFonts.poppins(
      fontSize: 24,
      fontWeight: FontWeight.w600,
      color: Theme.of(context).textTheme.headlineMedium?.color,
    );
  }

  // Headline Small: 20px, SemiBold, Poppins
  static TextStyle headlineSmall(BuildContext context) {
    return GoogleFonts.poppins(
      fontSize: 20,
      fontWeight: FontWeight.w600,
      color: Theme.of(context).textTheme.headlineSmall?.color,
    );
  }

  // Body Large: 16px, Regular, Inter
  static TextStyle bodyLarge(BuildContext context) {
    return GoogleFonts.inter(
      fontSize: 16,
      fontWeight: FontWeight.normal,
      color: Theme.of(context).textTheme.bodyLarge?.color,
    );
  }

  // Body Medium: 14px, Regular, Inter
  static TextStyle bodyMedium(BuildContext context) {
    return GoogleFonts.inter(
      fontSize: 14,
      fontWeight: FontWeight.normal,
      color: Theme.of(context).textTheme.bodyMedium?.color,
    );
  }

  // Body Small: 12px, Regular, Inter
  static TextStyle bodySmall(BuildContext context) {
    return GoogleFonts.inter(
      fontSize: 12,
      fontWeight: FontWeight.normal,
      color: Theme.of(context).textTheme.bodySmall?.color,
    );
  }

  // Button: 16px, SemiBold, Inter
  static TextStyle button(BuildContext context) {
    return GoogleFonts.inter(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: Theme.of(context).textTheme.labelLarge?.color,
    );
  }

  // Caption: 12px, Regular, Inter
  static TextStyle caption(BuildContext context) {
    return GoogleFonts.inter(
      fontSize: 12,
      fontWeight: FontWeight.normal,
      color: Theme.of(context).textTheme.bodySmall?.color,
    );
  }

  // Overline: 10px, Medium, Inter (uppercase)
  static TextStyle overline(BuildContext context) {
    return GoogleFonts.inter(
      fontSize: 10,
      fontWeight: FontWeight.w500,
      letterSpacing: 1.5,
      color: Theme.of(context).textTheme.labelSmall?.color,
    );
  }

  // Custom styles
  static TextStyle white(BuildContext context, TextStyle style) {
    return style.copyWith(color: Colors.white);
  }

  static TextStyle primary(BuildContext context, TextStyle style) {
    return style.copyWith(color: Theme.of(context).colorScheme.primary);
  }

  static TextStyle withColor(TextStyle style, Color color) {
    return style.copyWith(color: color);
  }

  static TextStyle withWeight(TextStyle style, FontWeight weight) {
    return style.copyWith(fontWeight: weight);
  }
}
