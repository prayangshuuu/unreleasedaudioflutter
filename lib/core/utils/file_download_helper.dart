import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

import '../api/api_client.dart';
import '../api/api_exception.dart';
import '../widgets/dialogs.dart';

/// Downloads a binary file (PDF/CSV/etc.) served by an authenticated API
/// endpoint to a temp directory, then opens it with the OS's default viewer.
/// Used for every "download PDF/CSV" action across the app.
Future<void> downloadAndOpen(
  BuildContext context, {
  required ApiClient client,
  required String path,
  required String fileName,
  Map<String, dynamic>? query,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  messenger.showSnackBar(const SnackBar(content: Text('Downloading…')));

  try {
    final dir = await getTemporaryDirectory();
    final savePath = '${dir.path}/$fileName';

    await client.download(path, savePath, query: query);

    messenger.hideCurrentSnackBar();
    await OpenFilex.open(savePath);
  } on ApiException catch (e) {
    messenger.hideCurrentSnackBar();
    if (context.mounted) showAppSnackBar(context, e.message, isError: true);
  } catch (_) {
    messenger.hideCurrentSnackBar();
    if (context.mounted) showAppSnackBar(context, 'Download failed.', isError: true);
  }
}
