import 'dart:io';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';

/// Judged by the first bytes, which is also what the server checks.
String imageType(Uint8List bytes) =>
    bytes.length > 3 && bytes[0] == 0x89 && bytes[1] == 0x50
    ? 'image/png'
    : 'image/jpeg';

/// One picture to go with a share. It stays on the phone until the preview.
class AttachPicture extends ConsumerWidget {
  const AttachPicture({super.key, required this.path, required this.onChanged});

  final String? path;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final reader = ref.read(screenshotReaderProvider);
    if (!reader.supported) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlinedButton.icon(
          onPressed: () async {
            final picked = await reader.pickForSharing();
            if (picked != null) onChanged(picked);
          },
          icon: const Icon(Icons.image_outlined),
          label: Text(l.addPicture),
        ),
        if (path case final chosen?) ...[
          const Gap(8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 220),
            child: Image.file(
              File(chosen),
              errorBuilder: (_, _, _) => const Icon(Icons.image),
            ),
          ),
          const Gap(8),
          Text(l.pictureNote),
          TextButton(
            onPressed: () => onChanged(null),
            child: Text(l.removePicture),
          ),
        ],
      ],
    );
  }
}

/// A shared picture, loaded through a signed link that expires in minutes.
class SharedPicture extends ConsumerWidget {
  const SharedPicture({super.key, required this.path});

  final String path;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Image.network(
      ref.read(apiProvider).fileUrl(path),
      errorBuilder: (_, _, _) => const Icon(Icons.broken_image),
    ),
  );
}
