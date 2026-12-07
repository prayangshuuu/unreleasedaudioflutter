import 'package:flutter/material.dart';

/// The Unreleased Audio three-color palette plus approved coral tints and
/// contrast-safe opacity derivatives.
abstract final class UAColors {
  static const coral = Color(0xFFFF7F50);
  static const coral80 = Color(0xFFFF9771);
  static const coral60 = Color(0xFFFFAF91);
  static const coral40 = Color(0xFFFFC8B2);
  static const coral20 = Color(0xFFFFE0D2);
  static const floral = Color(0xFFFFF8F3);
  static const jet = Color(0xFF343434);

  // Derived structural/opacity tokens (Jet / Floral only — never pure black/white).
  static const outlineLight = Color(0x1F343434); // Jet at ~12%
  static const outlineDark = Color(0x24FFF8F3); // Floral at ~14%
  static const jet60 = Color(0x99343434);
  static const jet40 = Color(0x66343434);
  static const jet50 = Color(0x80343434);
  static const jet12 = Color(0x1F343434);
  static const floral60 = Color(0x99FFF8F3);
  static const floral40 = Color(0x66FFF8F3);
  static const floral08 = Color(0x14FFF8F3);
  static const floral16 = Color(0x29FFF8F3);
  static const grainLight = Color(0x0DFFF8F3);
  static const grainDark = Color(0x0D343434);
}
