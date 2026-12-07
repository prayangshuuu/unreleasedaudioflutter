import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/ua_tokens.dart';
import 'ua_card.dart';
import 'ua_photo.dart';
import 'ua_tag.dart';

/// Shared release/track card: B&W artwork (`UAPhoto`), H3 track name first,
/// artist in Body, Caption metadata, and `UATag` status/type label.
class UATrackCard extends StatelessWidget {
  final String title;
  final String artist;
  final String meta;
  final String tag;
  final String? artworkUrl;
  final String? artworkFilePath;
  final IconData fallbackIcon;
  final VoidCallback? onTap;

  const UATrackCard({
    super.key,
    required this.title,
    required this.artist,
    required this.meta,
    required this.tag,
    this.artworkUrl,
    this.artworkFilePath,
    this.fallbackIcon = LucideIcons.disc3,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.ua;
    final textTheme = Theme.of(context).textTheme;

    return UACard(
      padding: EdgeInsets.all(tokens.spaceBase),
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          UAPhoto(
            networkUrl: artworkUrl,
            filePath: artworkFilePath,
            semanticLabel: '$title artwork',
            width: 80,
            height: 80,
            radius: tokens.radiusMd,
            fallbackIcon: fallbackIcon,
          ),
          SizedBox(width: tokens.spaceBase),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.headlineSmall,
                ),
                SizedBox(height: tokens.spaceXs),
                Text(
                  artist,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyMedium,
                ),
                SizedBox(height: tokens.spaceSm),
                Text(
                  meta,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(color: tokens.mutedInk),
                ),
                SizedBox(height: tokens.spaceSm),
                UATag(text: tag),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
