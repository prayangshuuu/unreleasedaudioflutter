import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/ua_tokens.dart';
import '../../../core/widgets/widgets.dart';

/// One row of a nested "child" list edited alongside a parent record — a
/// sub-genre, a country, or a credit role. [id] is null for a brand-new row
/// not yet persisted.
class ChildItemDraft {
  final int? id;
  final TextEditingController nameController;
  final TextEditingController? extraController;

  ChildItemDraft({this.id, String name = '', String? extra})
      : nameController = TextEditingController(text: name),
        extraController = extra == null ? null : TextEditingController(text: extra);
}

/// Result returned from [showParentChildEditor].
class ParentChildResult {
  final String parentName;
  final List<ChildItemDraft> children;
  final List<int> deletedChildIds;

  ParentChildResult({required this.parentName, required this.children, required this.deletedChildIds});
}

/// Shared dialog for the three catalog areas that manage a parent record
/// (genre / continent / credit category) alongside a nested list of children
/// (sub-genres / countries / credit roles). Used for both create and edit.
Future<ParentChildResult?> showParentChildEditor(
  BuildContext context, {
  required String title,
  required String parentLabel,
  String initialParentName = '',
  required String childLabel,
  String? extraLabel,
  List<ChildItemDraft>? initialChildren,
}) async {
  final parentController = TextEditingController(text: initialParentName);
  final children = List<ChildItemDraft>.from(initialChildren ?? const []);
  final deletedIds = <int>[];
  final formKey = GlobalKey<FormState>();

  return showDialog<ParentChildResult>(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          final tokens = context.ua;
          return AlertDialog(
            title: Text(title),
            content: SizedBox(
              width: double.maxFinite,
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextFormField(
                        controller: parentController,
                        decoration: InputDecoration(labelText: parentLabel),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                      ),
                      SizedBox(height: tokens.spaceBase),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(childLabel, style: Theme.of(context).textTheme.titleSmall),
                          IconButton(
                            icon: const Icon(LucideIcons.circlePlus),
                            onPressed: () => setState(() {
                              children.add(ChildItemDraft(extra: extraLabel != null ? '' : null));
                            }),
                          ),
                        ],
                      ),
                      for (final child in children)
                        Padding(
                          padding: EdgeInsets.only(bottom: tokens.spaceSm),
                          child: Row(
                            children: [
                              Expanded(
                                flex: extraLabel != null ? 2 : 1,
                                child: TextFormField(
                                  controller: child.nameController,
                                  decoration: const InputDecoration(labelText: 'Name', isDense: true),
                                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                                ),
                              ),
                              if (extraLabel != null) ...[
                                SizedBox(width: tokens.spaceSm),
                                Expanded(
                                  child: TextFormField(
                                    controller: child.extraController,
                                    decoration: InputDecoration(labelText: extraLabel, isDense: true),
                                    textCapitalization: TextCapitalization.characters,
                                  ),
                                ),
                              ],
                              IconButton(
                                icon: const Icon(LucideIcons.circleMinus),
                                onPressed: () => setState(() {
                                  if (child.id != null) deletedIds.add(child.id!);
                                  children.remove(child);
                                }),
                              ),
                            ],
                          ),
                        ),
                      if (children.isEmpty)
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: tokens.spaceSm),
                          child: Text(
                            'Add at least one.',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: tokens.mutedInk),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
              UAButton.primary(
                label: 'Save',
                expand: false,
                onPressed: () {
                  if (!(formKey.currentState?.validate() ?? false)) return;
                  if (children.isEmpty) return;
                  Navigator.pop(
                    context,
                    ParentChildResult(
                      parentName: parentController.text.trim(),
                      children: children,
                      deletedChildIds: deletedIds,
                    ),
                  );
                },
              ),
            ],
          );
        },
      );
    },
  );
}
