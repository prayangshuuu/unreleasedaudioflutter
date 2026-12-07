import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/ua_theme.dart';
import '../theme/ua_tokens.dart';
import 'widgets.dart';

/// Debug-only brand gallery displaying every shared component, typography role,
/// logo variant, and pattern in both Light and Dark mode.
class BrandGalleryScreen extends StatelessWidget {
  const BrandGalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Brand gallery'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Light'),
              Tab(text: 'Dark'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            Theme(
              data: UATheme.light,
              child: const _GalleryBody(),
            ),
            Theme(
              data: UATheme.dark,
              child: const _GalleryBody(),
            ),
          ],
        ),
      ),
    );
  }
}

class _GalleryBody extends StatefulWidget {
  const _GalleryBody();

  @override
  State<_GalleryBody> createState() => _GalleryBodyState();
}

class _GalleryBodyState extends State<_GalleryBody> {
  bool _playing = false;
  final _fieldController = TextEditingController(text: 'Midnight rough mix');

  @override
  void dispose() {
    _fieldController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ua;
    final textTheme = Theme.of(context).textTheme;

    return ColoredBox(
      color: tokens.surface,
      child: ListView(
        padding: EdgeInsets.all(tokens.screenHorizontal),
        children: [
          Text('Colors', style: textTheme.headlineSmall),
          SizedBox(height: tokens.spaceMd),
          Wrap(
            spacing: tokens.spaceSm,
            runSpacing: tokens.spaceSm,
            children: [
              _Swatch(label: 'Coral', color: tokens.coral, textColor: tokens.jet),
              _Swatch(label: 'Floral', color: tokens.floral, textColor: tokens.jet),
              _Swatch(label: 'Jet', color: tokens.jet, textColor: tokens.floral),
              _Swatch(label: 'Coral 80', color: tokens.coral80, textColor: tokens.jet),
              _Swatch(label: 'Coral 60', color: tokens.coral60, textColor: tokens.jet),
              _Swatch(label: 'Coral 40', color: tokens.coral40, textColor: tokens.jet),
              _Swatch(label: 'Coral 20', color: tokens.coral20, textColor: tokens.jet),
            ],
          ),
          SizedBox(height: tokens.spaceXl),
          Text('Logos', style: textTheme.headlineSmall),
          SizedBox(height: tokens.spaceMd),
          UACard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const UALogo(variant: UALogoVariant.mark, size: 40),
                SizedBox(height: tokens.spaceBase),
                const UALogo(variant: UALogoVariant.horizontal, width: 200),
                SizedBox(height: tokens.spaceBase),
                const UALogo(variant: UALogoVariant.lockup, width: 140),
              ],
            ),
          ),
          SizedBox(height: tokens.spaceXl),
          Text('Buttons', style: textTheme.headlineSmall),
          SizedBox(height: tokens.spaceMd),
          UAButton.primary(
            label: 'Upload demo',
            icon: LucideIcons.upload,
            onPressed: () {},
          ),
          SizedBox(height: tokens.spaceMd),
          UAButton.secondary(
            label: 'Save draft',
            icon: LucideIcons.check,
            onPressed: () {},
          ),
          SizedBox(height: tokens.spaceMd),
          UAButton.ghost(
            label: 'Cancel',
            onPressed: () {},
          ),
          SizedBox(height: tokens.spaceMd),
          UAButton.primary(
            label: 'Uploading',
            isLoading: true,
            onPressed: () {},
          ),
          SizedBox(height: tokens.spaceXl),
          Text('Tags & icons', style: textTheme.headlineSmall),
          SizedBox(height: tokens.spaceMd),
          Wrap(
            spacing: tokens.spaceSm,
            runSpacing: tokens.spaceSm,
            children: const [
              UATag(text: 'Demo'),
              UATag(text: 'New demo', variant: UATagVariant.coral),
              UATag(text: 'Live take', variant: UATagVariant.jet),
              UATag(text: 'Draft', variant: UATagVariant.outline),
            ],
          ),
          SizedBox(height: tokens.spaceBase),
          Row(
            children: [
              const UAIcon(LucideIcons.music, size: UAIconScale.sm),
              SizedBox(width: tokens.spaceBase),
              const UAIcon(LucideIcons.disc3, size: UAIconScale.md),
              SizedBox(width: tokens.spaceBase),
              const UAIcon(LucideIcons.radio, size: UAIconScale.lg),
              SizedBox(width: tokens.spaceBase),
              const UAIcon(LucideIcons.headphones, size: UAIconScale.xl),
            ],
          ),
          SizedBox(height: tokens.spaceXl),
          Text('Inputs', style: textTheme.headlineSmall),
          SizedBox(height: tokens.spaceMd),
          UATextField(
            controller: _fieldController,
            label: 'Track title',
            helperText: 'Keep it short and clear.',
            prefixIcon: const Icon(LucideIcons.music),
          ),
          SizedBox(height: tokens.spaceXl),
          Text('Cards, track card & player', style: textTheme.headlineSmall),
          SizedBox(height: tokens.spaceMd),
          const UATrackCard(
            title: '3 AM Tape Echo',
            artist: '0xNova',
            meta: 'Posted 2 hours ago · 3:42 · Demo',
            tag: 'New demo',
          ),
          SizedBox(height: tokens.spaceBase),
          UAPlayer(
            title: '3 AM Tape Echo',
            subtitle: '0xNova · Rough bounce',
            durationLabel: '3:42',
            isPlaying: _playing,
            onTogglePlay: () => setState(() => _playing = !_playing),
          ),
          SizedBox(height: tokens.spaceBase),
          UACard.coral(
            child: Text(
              'Hear it first. Raw takes straight from the room.',
              style: textTheme.titleMedium?.copyWith(color: tokens.jet),
            ),
          ),
          SizedBox(height: tokens.spaceXl),
          Text('Loader & empty state', style: textTheme.headlineSmall),
          SizedBox(height: tokens.spaceMd),
          const UACard(
            child: Column(
              children: [
                UALoader(message: 'Loading your takes'),
              ],
            ),
          ),
          SizedBox(height: tokens.spaceBase),
          UACard(
            child: UAEmptyState(
              message: 'No demos yet. Upload your first rough take.',
              actionLabel: 'Upload demo',
              onAction: () {},
            ),
          ),
          SizedBox(height: tokens.spaceXl),
          Text('Pattern (Echo)', style: textTheme.headlineSmall),
          SizedBox(height: tokens.spaceMd),
          UACard(
            padding: EdgeInsets.zero,
            child: SizedBox(
              height: 140,
              child: Stack(
                children: [
                  const Positioned.fill(
                    child: UAPattern(kind: UAPatternKind.echo, width: 220, height: 140),
                  ),
                  Padding(
                    padding: EdgeInsets.all(tokens.spaceLg),
                    child: Text('One pattern per screen.', style: textTheme.titleMedium),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  final String label;
  final Color color;
  final Color textColor;

  const _Swatch({required this.label, required this.color, required this.textColor});

  @override
  Widget build(BuildContext context) {
    final tokens = context.ua;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: tokens.spaceMd, vertical: tokens.spaceSm),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(tokens.radiusSm),
        border: Border.all(color: tokens.hairline),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: textColor,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}
