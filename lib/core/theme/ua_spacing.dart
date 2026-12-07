import 'package:flutter/material.dart';

/// 8-pt-base spacing, radius, and sizing constants for Unreleased Audio.
abstract final class UASpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double base = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
  static const double xxxl = 64;

  /// Standard horizontal screen margin.
  static const double screenHorizontal = 24;

  /// Standard button height.
  static const double buttonHeight = 52;

  /// Minimum interactive tap target size (48x48).
  static const double minTapTarget = 48;

  static const EdgeInsets screenPadding = EdgeInsets.symmetric(
    horizontal: screenHorizontal,
    vertical: base,
  );
  static const EdgeInsets cardPadding = EdgeInsets.all(lg);
  static const EdgeInsets listPadding = EdgeInsets.fromLTRB(
    screenHorizontal,
    base,
    screenHorizontal,
    lg,
  );
}

/// Corner radii aligned with the brand system.
abstract final class UARadius {
  static const double xs = 4;
  static const double sm = 8;
  static const double chip = 10;
  static const double md = 16;
  static const double lg = 24;
  static const double pill = 9999;

  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius chipAll = BorderRadius.all(Radius.circular(chip));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius sheetTop = BorderRadius.vertical(top: Radius.circular(lg));
}

/// Approved icon sizes (16 / 24 / 32 / 48 only).
abstract final class UAIconSize {
  static const double sm = 16;
  static const double md = 24;
  static const double lg = 32;
  static const double xl = 48;
}
