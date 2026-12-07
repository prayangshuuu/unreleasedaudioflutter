import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/ua_spacing.dart';
import '../theme/ua_tokens.dart';
import 'ua_card.dart';
import 'ua_signal_bars.dart';

/// Branded audio player surface: Jet panel, Coral Signal waveform, Coral play
/// button with Jet icon, and Floral White text.
class UAPlayer extends StatelessWidget {
  final String title;
  final String subtitle;
  final String durationLabel;
  final bool isPlaying;
  final VoidCallback? onTogglePlay;

  const UAPlayer({
    super.key,
    required this.title,
    required this.subtitle,
    required this.durationLabel,
    this.isPlaying = false,
    this.onTogglePlay,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.ua;
    final textTheme = Theme.of(context).textTheme;

    return UACard.jet(
      padding: EdgeInsets.all(tokens.spaceBase),
      child: Row(
        children: [
          Semantics(
            button: true,
            label: isPlaying ? 'Pause $title' : 'Play $title',
            child: Material(
              color: tokens.coral,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onTogglePlay,
                child: SizedBox(
                  width: UASpacing.minTapTarget,
                  height: UASpacing.minTapTarget,
                  child: Icon(
                    isPlaying ? LucideIcons.pause : LucideIcons.play,
                    size: UAIconSize.md,
                    color: tokens.jet,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: tokens.spaceBase),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyMedium?.copyWith(
                    color: tokens.floral,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: tokens.spaceXs),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: tokens.floral.withValues(alpha: 0.65),
                  ),
                ),
                SizedBox(height: tokens.spaceSm),
                Row(
                  children: [
                    Expanded(
                      child: UASignalBars(
                        barCount: 16,
                        width: 160,
                        height: 20,
                        color: tokens.coral,
                        animate: isPlaying,
                      ),
                    ),
                    SizedBox(width: tokens.spaceSm),
                    Text(
                      durationLabel,
                      style: textTheme.bodySmall?.copyWith(color: tokens.floral),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
