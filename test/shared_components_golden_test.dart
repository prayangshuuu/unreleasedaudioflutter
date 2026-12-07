import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:unreleased_audio/core/theme/ua_colors.dart';
import 'package:unreleased_audio/core/theme/ua_spacing.dart';
import 'package:unreleased_audio/core/theme/ua_theme.dart';
import 'package:unreleased_audio/core/theme/ua_tokens.dart';
import 'package:unreleased_audio/core/widgets/widgets.dart';

Widget _buildShowcase(ThemeData theme, {double textScale = 1.0}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: theme,
    home: MediaQuery(
      data: MediaQueryData(
        size: const Size(420, 960),
        textScaler: TextScaler.linear(textScale),
        disableAnimations: true,
      ),
      child: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(UASpacing.lg),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    UALogo(
                      variant: UALogoVariant.horizontal,
                      color: theme.brightness == Brightness.dark
                          ? UALogoColor.floral
                          : UALogoColor.jet,
                      includeClearSpace: false,
                    ),
                    const UAIcon(LucideIcons.disc3, accentOnDark: true),
                  ],
                ),
                const SizedBox(height: UASpacing.base),
                UAButton.primary(label: 'Primary coral', onPressed: () {}),
                const SizedBox(height: UASpacing.sm),
                UAButton.secondary(label: 'Secondary action', onPressed: () {}),
                const SizedBox(height: UASpacing.sm),
                UAButton.ghost(label: 'Ghost outline', onPressed: () {}),
                const SizedBox(height: UASpacing.base),
                UACard(
                  variant: UACardVariant.surface,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Wrap(
                        spacing: UASpacing.sm,
                        runSpacing: UASpacing.sm,
                        children: [
                          UATag(text: 'Draft', variant: UATagVariant.tint),
                          UATag(text: 'Live', variant: UATagVariant.coral),
                          UATag(text: 'Master', variant: UATagVariant.jet),
                          UATag(text: 'ISRC', variant: UATagVariant.outline),
                        ],
                      ),
                      const SizedBox(height: UASpacing.md),
                      const UATextField(
                        label: 'Release title',
                        hintText: 'Late night tape',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: UASpacing.base),
                const UATrackCard(
                  title: 'Demo 04 (unmastered)',
                  artist: 'Zero & the Band',
                  meta: 'Single · 03:42 · WAV',
                  tag: 'In review',
                ),
                const SizedBox(height: UASpacing.base),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    UASignalBars(animate: false),
                    Expanded(child: UALoader(message: 'Loading audio')),
                  ],
                ),
                const SizedBox(height: UASpacing.base),
                UAEmptyState(
                  message: 'No releases yet',
                  detail: 'Upload your first track when you are ready.',
                  actionLabel: 'New release',
                  onAction: () {},
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  test('brand tokens match light/dark schemes with zero pure black/white', () {
    expect(UATheme.light.colorScheme.surface, UAColors.floral);
    expect(UATheme.light.colorScheme.onSurface, UAColors.jet);
    expect(UATheme.light.colorScheme.primary, UAColors.coral);
    expect(UATheme.light.colorScheme.onPrimary, UAColors.jet);

    expect(UATheme.dark.colorScheme.surface, UAColors.jet);
    expect(UATheme.dark.colorScheme.onSurface, UAColors.floral);
    expect(UATheme.dark.colorScheme.primary, UAColors.coral);
    expect(UATheme.dark.colorScheme.onPrimary, UAColors.jet);

    expect(UATheme.light.extension<UATokens>(), isNotNull);
    expect(UATheme.dark.extension<UATokens>(), isNotNull);
  });

  testWidgets('shared components render at 1.3x text scale without overflow', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 960));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(_buildShowcase(UATheme.light, textScale: 1.3));
    await tester.pump();
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(_buildShowcase(UATheme.dark, textScale: 1.3));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('shared components golden - light mode', (tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 960));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(_buildShowcase(UATheme.light));
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(Scaffold),
      matchesGoldenFile('goldens/shared_components_light.png'),
    );
  });

  testWidgets('shared components golden - dark mode', (tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 960));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(_buildShowcase(UATheme.dark));
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(Scaffold),
      matchesGoldenFile('goldens/shared_components_dark.png'),
    );
  });
}
