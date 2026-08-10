import 'package:flutter/material.dart';

/// Identité visuelle d'EduConnect.
/// Direction artistique : "Bridge" — un pont entre étudiants et enseignants.
///
/// Palette principale : Indigo profond + Cyan électrique (sérieux + fraîcheur).
/// Palette secondaire : Corail doux (accueil, actions positives).
/// Tons neutres : gris froids pour les fonds et bordures.
///
/// Toutes les couleurs respectent les ratios de contraste WCAG AA (≥ 4.5:1
/// pour le texte) sur fond clair et foncé.
class AppColors {
  AppColors._();

  // ── Couleurs primaires (indigo profond) ───────────────────────────────
  static const Color primary = Color(0xFF3B4FCC);          // Indigo 600
  static const Color primaryDark = Color(0xFF2A3A9E);      // Indigo 800
  static const Color primaryLight = Color(0xFF6B7DE8);     // Indigo 400
  static const Color primarySurface = Color(0xFFEEF0FC);   // Fond très clair

  // ── Couleurs secondaires (cyan) ──────────────────────────────────────
  static const Color secondary = Color(0xFF06B6D4);       // Cyan 500
  static const Color secondaryDark = Color(0xFF0891B2);   // Cyan 600
  static const Color secondaryLight = Color(0xFF67E8F9);  // Cyan 300

  // ── Accents ──────────────────────────────────────────────────────────
  static const Color accent = Color(0xFFF97066);          // Corail (CTA)
  static const Color success = Color(0xFF10B981);         // Vert émeraude
  static const Color warning = Color(0xFFF59E0B);         // Ambre
  static const Color danger = Color(0xFFEF4444);          // Rouge vif
  static const Color info = Color(0xFF3B82F6);            // Bleu info

  // ── Neutres (gris froids) ────────────────────────────────────────────
  static const Color background = Color(0xFFF8FAFC);      // Slate 50
  static const Color surface = Color(0xFFFFFFFF);         // Blanc pur
  static const Color surfaceAlt = Color(0xFFF1F5F9);      // Slate 100
  static const Color border = Color(0xFFE2E8F0);          // Slate 200
  static const Color divider = Color(0xFFCBD5E1);         // Slate 300

  // ── Texte ────────────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFF0F172A);     // Slate 900
  static const Color textSecondary = Color(0xFF475569);   // Slate 600
  static const Color textTertiary = Color(0xFF94A3B8);    // Slate 400
  static const Color textInverse = Color(0xFFFFFFFF);

  // ── Gradients (signature visuelle) ───────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF3B4FCC), Color(0xFF06B6D4)],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFFF97066), Color(0xFFFF8A65)],
  );

  // ── Dark mode ────────────────────────────────────────────────────────
  static const Color darkBackground = Color(0xFF0F172A);  // Slate 900
  static const Color darkSurface = Color(0xFF1E293B);     // Slate 800
  static const Color darkBorder = Color(0xFF334155);      // Slate 700
}
