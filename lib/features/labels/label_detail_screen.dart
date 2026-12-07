import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/api/api_exception.dart';
import '../../core/theme/ua_spacing.dart';
import '../../core/theme/ua_tokens.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/widgets.dart';
import 'label_form_screen.dart';
import 'label_model.dart';
import 'label_repository.dart';

class LabelDetailScreen extends ConsumerWidget {
  final String labelId;

  const LabelDetailScreen({super.key, required this.labelId});

  Future<void> _edit(BuildContext context, WidgetRef ref, LabelModel label) async {
    final updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => LabelFormScreen(label: label)),
    );
    if (updated == true) {
      ref.invalidate(labelDetailProvider(labelId));
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final confirmed = await confirmDialog(
      context,
      title: 'Delete label',
      message: 'This permanently removes the label. Labels with active releases cannot be deleted.',
      confirmLabel: 'Delete',
    );
    if (!confirmed) return;

    try {
      await ref.read(labelRepositoryProvider).delete(labelId);
      if (context.mounted) {
        showAppSnackBar(context, 'Label deleted.');
        Navigator.of(context).pop(true);
      }
    } on ApiException catch (e) {
      if (context.mounted) showAppSnackBar(context, e.message, isError: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final labelAsync = ref.watch(labelDetailProvider(labelId));
    final tokens = context.ua;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Label'),
        actions: [
          labelAsync.maybeWhen(
            data: (label) => IconButton(
              tooltip: 'Edit label',
              icon: const Icon(LucideIcons.pencil, size: UAIconSize.md),
              onPressed: () => _edit(context, ref, label),
            ),
            orElse: () => const SizedBox.shrink(),
          ),
          IconButton(
            tooltip: 'Delete label',
            icon: const Icon(LucideIcons.trash2, size: UAIconSize.md),
            onPressed: () => _delete(context, ref),
          ),
        ],
      ),
      body: AsyncValueView(
        value: labelAsync,
        onRetry: () => ref.invalidate(labelDetailProvider(labelId)),
        data: (label) => ListView(
          padding: EdgeInsets.symmetric(horizontal: tokens.screenHorizontal, vertical: tokens.spaceBase),
          children: [
            Center(
              child: Column(
                children: [
                  if (label.imageUrl != null)
                    UAPhoto(
                      networkUrl: label.imageUrl,
                      semanticLabel: '${label.name} logo',
                      width: 80,
                      height: 80,
                      radius: UARadius.pill,
                      grain: false,
                      fallbackIcon: LucideIcons.building2,
                    )
                  else
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: tokens.coral20,
                      foregroundColor: tokens.jet,
                      child: Text(
                        label.name.isNotEmpty ? label.name[0].toUpperCase() : '?',
                        style: textTheme.headlineMedium?.copyWith(color: tokens.jet),
                      ),
                    ),
                  SizedBox(height: tokens.spaceMd),
                  Text(label.name, style: textTheme.titleLarge),
                  if (label.featuredOnLanding)
                    Padding(
                      padding: EdgeInsets.only(top: tokens.spaceXs),
                      child: const StatusBadge(status: 'featured'),
                    ),
                ],
              ),
            ),
            SizedBox(height: tokens.spaceLg),
            SectionCard(
              title: 'Overview',
              child: Column(
                children: [
                  if (label.slug != null) LabeledValue(label: 'Slug', value: label.slug!),
                  if (label.owner != null) LabeledValue(label: 'Owner', value: label.owner!.name),
                  if (label.artistsCount != null) LabeledValue(label: 'Artists', value: '${label.artistsCount}'),
                  LabeledValue(label: 'Created', value: AppFormatters.date(label.createdAt?.toIso8601String())),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
