import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_exception.dart';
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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Label'),
        actions: [
          labelAsync.maybeWhen(
            data: (label) => IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => _edit(context, ref, label),
            ),
            orElse: () => const SizedBox.shrink(),
          ),
          IconButton(icon: const Icon(Icons.delete_outline_rounded), onPressed: () => _delete(context, ref)),
        ],
      ),
      body: AsyncValueView(
        value: labelAsync,
        onRetry: () => ref.invalidate(labelDetailProvider(labelId)),
        data: (label) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundImage: label.imageUrl != null ? NetworkImage(label.imageUrl!) : null,
                    child: label.imageUrl == null
                        ? Text(
                            label.name.isNotEmpty ? label.name[0].toUpperCase() : '?',
                            style: const TextStyle(fontSize: 28),
                          )
                        : null,
                  ),
                  const SizedBox(height: 10),
                  Text(label.name, style: Theme.of(context).textTheme.titleLarge),
                  if (label.featuredOnLanding)
                    const Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: StatusBadge(status: 'featured'),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),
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
