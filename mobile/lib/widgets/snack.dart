import 'package:flutter/material.dart';

import '../theme/sky_palette.dart';

/// A floating confirmation (or error) SnackBar in the sky palette.
/// The content uses a [Builder] so it picks up the palette of the Scaffold
/// it is shown in, which also works when shown via a root messenger key.
SnackBar buildAppSnack(String message, {bool error = false}) {
  return SnackBar(
    duration: const Duration(seconds: 3),
    content: Builder(builder: (context) {
      final p = context.sky;
      final color = error ? p.expense : p.income;
      return Row(
        children: [
          Icon(error ? Icons.error_outline : Icons.check_circle_outline,
              color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(message)),
        ],
      );
    }),
  );
}

/// Shows [buildAppSnack], replacing any SnackBar currently visible.
void showAppSnack(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(buildAppSnack(message, error: error));
}
