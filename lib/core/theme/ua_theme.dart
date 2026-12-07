import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'ua_colors.dart';
import 'ua_spacing.dart';
import 'ua_tokens.dart';
import 'ua_typography.dart';

/// Hand-crafted light ColorScheme (never ColorScheme.fromSeed).
const ColorScheme uaLightScheme = ColorScheme(
  brightness: Brightness.light,
  primary: UAColors.coral,
  onPrimary: UAColors.jet,
  primaryContainer: UAColors.coral20,
  onPrimaryContainer: UAColors.jet,
  secondary: UAColors.jet,
  onSecondary: UAColors.floral,
  secondaryContainer: UAColors.coral40,
  onSecondaryContainer: UAColors.jet,
  tertiary: UAColors.coral60,
  onTertiary: UAColors.jet,
  tertiaryContainer: UAColors.coral20,
  onTertiaryContainer: UAColors.jet,
  error: UAColors.jet,
  onError: UAColors.floral,
  errorContainer: UAColors.coral20,
  onErrorContainer: UAColors.jet,
  surface: UAColors.floral,
  onSurface: UAColors.jet,
  surfaceDim: UAColors.coral20,
  surfaceBright: UAColors.floral,
  surfaceContainerLowest: UAColors.floral,
  surfaceContainerLow: UAColors.floral,
  surfaceContainer: UAColors.floral,
  surfaceContainerHigh: UAColors.coral20,
  surfaceContainerHighest: UAColors.coral20,
  onSurfaceVariant: UAColors.jet60,
  outline: UAColors.outlineLight,
  outlineVariant: UAColors.outlineLight,
  shadow: Colors.transparent,
  scrim: UAColors.jet50,
  inverseSurface: UAColors.jet,
  onInverseSurface: UAColors.floral,
  inversePrimary: UAColors.coral,
  surfaceTint: Colors.transparent,
);

/// Hand-crafted dark ColorScheme swapping Floral White and Jet Black.
const ColorScheme uaDarkScheme = ColorScheme(
  brightness: Brightness.dark,
  primary: UAColors.coral,
  onPrimary: UAColors.jet,
  primaryContainer: UAColors.coral,
  onPrimaryContainer: UAColors.jet,
  secondary: UAColors.floral,
  onSecondary: UAColors.jet,
  secondaryContainer: UAColors.floral08,
  onSecondaryContainer: UAColors.floral,
  tertiary: UAColors.coral80,
  onTertiary: UAColors.jet,
  tertiaryContainer: UAColors.floral08,
  onTertiaryContainer: UAColors.floral,
  error: UAColors.floral,
  onError: UAColors.jet,
  errorContainer: UAColors.floral16,
  onErrorContainer: UAColors.floral,
  surface: UAColors.jet,
  onSurface: UAColors.floral,
  surfaceDim: UAColors.jet,
  surfaceBright: UAColors.jet,
  surfaceContainerLowest: UAColors.jet,
  surfaceContainerLow: UAColors.jet,
  surfaceContainer: UAColors.jet,
  surfaceContainerHigh: UAColors.floral08,
  surfaceContainerHighest: UAColors.floral08,
  onSurfaceVariant: UAColors.floral60,
  outline: UAColors.outlineDark,
  outlineVariant: UAColors.outlineDark,
  shadow: Colors.transparent,
  scrim: UAColors.jet50,
  inverseSurface: UAColors.floral,
  onInverseSurface: UAColors.jet,
  inversePrimary: UAColors.coral,
  surfaceTint: Colors.transparent,
);

/// Central Material 3 theme builder for Unreleased Audio.
abstract final class UATheme {
  static final ThemeData light = _build(Brightness.light);
  static final ThemeData dark = _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme = isDark ? uaDarkScheme : uaLightScheme;
    final tokens = isDark ? UATokens.dark : UATokens.light;
    final textTheme = UATypography.textTheme(scheme.onSurface);
    final focusBorderColor = isDark ? UAColors.coral : UAColors.jet;
    final ghostColor = isDark ? UAColors.floral : UAColors.jet;
    final linkColor = isDark ? UAColors.coral : UAColors.jet;
    final splashOverlay = isDark ? UAColors.floral08 : UAColors.coral20;

    final primaryButtonStyle = ButtonStyle(
      elevation: const WidgetStatePropertyAll(0),
      shadowColor: const WidgetStatePropertyAll(Colors.transparent),
      surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
      minimumSize: const WidgetStatePropertyAll(Size(0, UASpacing.buttonHeight)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: UASpacing.lg, vertical: UASpacing.md),
      ),
      shape: const WidgetStatePropertyAll(StadiumBorder()),
      textStyle: WidgetStatePropertyAll(textTheme.labelLarge),
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return isDark ? UAColors.floral08 : UAColors.coral20;
        }
        if (states.contains(WidgetState.pressed) || states.contains(WidgetState.hovered)) {
          return UAColors.coral80;
        }
        return UAColors.coral;
      }),
      foregroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return isDark ? UAColors.floral40 : UAColors.jet40;
        }
        return UAColors.jet;
      }),
      overlayColor: WidgetStatePropertyAll(
        isDark ? UAColors.jet12 : UAColors.coral80.withValues(alpha: 0.4),
      ),
    );

    final outlinedButtonStyle = ButtonStyle(
      elevation: const WidgetStatePropertyAll(0),
      shadowColor: const WidgetStatePropertyAll(Colors.transparent),
      minimumSize: const WidgetStatePropertyAll(Size(0, UASpacing.buttonHeight)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: UASpacing.lg, vertical: UASpacing.md),
      ),
      shape: const WidgetStatePropertyAll(StadiumBorder()),
      textStyle: WidgetStatePropertyAll(textTheme.labelLarge),
      backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
      foregroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return tokens.disabledInk;
        return ghostColor;
      }),
      side: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return BorderSide(color: tokens.hairline, width: 1);
        }
        return BorderSide(color: ghostColor, width: 1);
      }),
      overlayColor: WidgetStatePropertyAll(splashOverlay),
    );

    final textButtonStyle = ButtonStyle(
      elevation: const WidgetStatePropertyAll(0),
      minimumSize: const WidgetStatePropertyAll(Size(0, UASpacing.minTapTarget)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: UASpacing.base, vertical: UASpacing.sm),
      ),
      shape: const WidgetStatePropertyAll(StadiumBorder()),
      foregroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return tokens.disabledInk;
        return linkColor;
      }),
      textStyle: WidgetStatePropertyAll(
        textTheme.labelLarge?.copyWith(
          decoration: isDark ? TextDecoration.none : TextDecoration.underline,
          decorationColor: linkColor,
        ),
      ),
      overlayColor: WidgetStatePropertyAll(splashOverlay),
    );

    final overlayStyle = SystemUiOverlayStyle(
      statusBarColor: scheme.surface,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: scheme.surface,
      systemNavigationBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      systemNavigationBarDividerColor: Colors.transparent,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: UATypography.fontFamily,
      colorScheme: scheme,
      textTheme: textTheme,
      extensions: [tokens],
      scaffoldBackgroundColor: scheme.surface,
      splashFactory: InkRipple.splashFactory,
      splashColor: splashOverlay,
      highlightColor: splashOverlay,
      hoverColor: splashOverlay,
      focusColor: splashOverlay,
      shadowColor: Colors.transparent,
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: focusBorderColor,
        selectionColor: isDark ? UAColors.coral40.withValues(alpha: 0.35) : UAColors.coral20,
        selectionHandleColor: focusBorderColor,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: textTheme.headlineSmall,
        iconTheme: IconThemeData(color: scheme.onSurface, size: UAIconSize.md),
        actionsIconTheme: IconThemeData(color: scheme.onSurface, size: UAIconSize.md),
        systemOverlayStyle: overlayStyle,
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shadowColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        color: scheme.surface,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: UARadius.lgAll,
          side: BorderSide(color: tokens.hairline, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surface,
        hintStyle: textTheme.bodyMedium?.copyWith(color: tokens.mutedInk),
        labelStyle: textTheme.bodyMedium?.copyWith(color: tokens.mutedInk),
        floatingLabelStyle: textTheme.bodySmall?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
        errorStyle: textTheme.bodySmall?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
        prefixIconColor: tokens.mutedInk,
        suffixIconColor: tokens.mutedInk,
        border: OutlineInputBorder(
          borderRadius: UARadius.mdAll,
          borderSide: BorderSide(color: tokens.hairline, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: UARadius.mdAll,
          borderSide: BorderSide(color: tokens.hairline, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: UARadius.mdAll,
          borderSide: BorderSide(color: focusBorderColor, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: UARadius.mdAll,
          borderSide: BorderSide(color: scheme.onSurface, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: UARadius.mdAll,
          borderSide: BorderSide(color: focusBorderColor, width: 2),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: UARadius.mdAll,
          borderSide: BorderSide(color: tokens.hairline, width: 1),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: UASpacing.base,
          vertical: UASpacing.base,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(style: primaryButtonStyle),
      elevatedButtonTheme: ElevatedButtonThemeData(style: primaryButtonStyle),
      outlinedButtonTheme: OutlinedButtonThemeData(style: outlinedButtonStyle),
      textButtonTheme: TextButtonThemeData(style: textButtonStyle),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(UASpacing.minTapTarget, UASpacing.minTapTarget),
          foregroundColor: scheme.onSurface,
          highlightColor: splashOverlay,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        disabledElevation: 0,
        backgroundColor: UAColors.coral,
        foregroundColor: UAColors.jet,
        shape: const StadiumBorder(),
        extendedTextStyle: textTheme.labelLarge?.copyWith(color: UAColors.jet),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        elevation: 0,
        indicatorColor: isDark ? Colors.transparent : UAColors.coral20,
        indicatorShape: const StadiumBorder(),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return textTheme.bodySmall?.copyWith(
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            color: isSelected
                ? (isDark ? UAColors.coral : UAColors.jet)
                : tokens.mutedInk,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: UAIconSize.md,
            color: isSelected
                ? (isDark ? UAColors.coral : UAColors.jet)
                : tokens.mutedInk,
          );
        }),
      ),
      tabBarTheme: TabBarThemeData(
        dividerColor: tokens.hairline,
        dividerHeight: 1,
        indicatorSize: TabBarIndicatorSize.label,
        indicatorColor: isDark ? UAColors.coral : UAColors.jet,
        labelColor: isDark ? UAColors.coral : UAColors.jet,
        unselectedLabelColor: tokens.mutedInk,
        labelStyle: textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
        unselectedLabelStyle: textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w400),
        overlayColor: WidgetStatePropertyAll(splashOverlay),
      ),
      chipTheme: ChipThemeData(
        elevation: 0,
        pressElevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        backgroundColor: isDark ? UAColors.floral08 : UAColors.coral20,
        selectedColor: UAColors.coral,
        disabledColor: tokens.hairline,
        padding: const EdgeInsets.symmetric(horizontal: UASpacing.sm, vertical: UASpacing.xs),
        labelStyle: textTheme.labelSmall?.copyWith(color: UAColors.jet),
        secondaryLabelStyle: textTheme.labelSmall?.copyWith(color: UAColors.jet),
        checkmarkColor: UAColors.jet,
        iconTheme: const IconThemeData(size: UAIconSize.sm, color: UAColors.jet),
        shape: const RoundedRectangleBorder(borderRadius: UARadius.chipAll),
        side: BorderSide.none,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          elevation: const WidgetStatePropertyAll(0),
          shape: const WidgetStatePropertyAll(StadiumBorder()),
          side: WidgetStatePropertyAll(BorderSide(color: tokens.hairline, width: 1)),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return UAColors.coral;
            return scheme.surface;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return UAColors.jet;
            return scheme.onSurface;
          }),
          textStyle: WidgetStatePropertyAll(textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        elevation: 0,
        backgroundColor: isDark ? UAColors.floral : UAColors.jet,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: isDark ? UAColors.jet : UAColors.floral,
        ),
        actionTextColor: UAColors.coral,
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(borderRadius: UARadius.mdAll),
      ),
      dialogTheme: DialogThemeData(
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        backgroundColor: scheme.surface,
        barrierColor: tokens.scrim,
        shape: RoundedRectangleBorder(
          borderRadius: UARadius.lgAll,
          side: BorderSide(color: tokens.hairline, width: 1),
        ),
        titleTextStyle: textTheme.headlineSmall,
        contentTextStyle: textTheme.bodyMedium,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        backgroundColor: scheme.surface,
        modalBarrierColor: tokens.scrim,
        shape: const RoundedRectangleBorder(borderRadius: UARadius.sheetTop),
      ),
      dividerTheme: DividerThemeData(
        color: tokens.hairline,
        thickness: 1,
        space: 1,
      ),
      popupMenuTheme: PopupMenuThemeData(
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        color: scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: UARadius.mdAll,
          side: BorderSide(color: tokens.hairline, width: 1),
        ),
        textStyle: textTheme.bodyMedium,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: isDark ? UAColors.coral : UAColors.jet,
        linearTrackColor: tokens.hairline,
        circularTrackColor: tokens.hairline,
      ),
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: UASpacing.base,
          vertical: UASpacing.xs,
        ),
        iconColor: scheme.onSurface,
        textColor: scheme.onSurface,
        titleTextStyle: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
        subtitleTextStyle: textTheme.bodySmall?.copyWith(color: tokens.mutedInk),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return UAColors.jet;
          return tokens.mutedInk;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return UAColors.coral;
          return tokens.hairline;
        }),
        trackOutlineColor: WidgetStatePropertyAll(tokens.hairline),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return UAColors.coral;
          return Colors.transparent;
        }),
        checkColor: const WidgetStatePropertyAll(UAColors.jet),
        side: BorderSide(color: scheme.onSurface, width: 1.5),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(4))),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return focusBorderColor;
          return tokens.mutedInk;
        }),
      ),
    );
  }
}
