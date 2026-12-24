import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';

/// Preview the image and consent before it is read (FR-THR-02).
class ScreenshotPicker extends ConsumerStatefulWidget {
  const ScreenshotPicker({super.key, required this.onText});

  final ValueChanged<String> onText;

  @override
  ConsumerState<ScreenshotPicker> createState() => _ScreenshotPickerState();
}

class _ScreenshotPickerState extends ConsumerState<ScreenshotPicker> {
  String? _path;
  bool _empty = false;

  late final _reader = ref.read(screenshotReaderProvider);

  @override
  void dispose() {
    if (_path case final path?) _reader.discard(path);
    super.dispose();
  }

  Future<void> _pick() async {
    final path = await _reader.pick();
    if (path == null || !mounted) return;
    setState(() {
      _path = path;
      _empty = false;
    });
  }

  Future<void> _read(String path) async {
    var text = '';
    try {
      text = (await _reader.read(path)).trim();
    } catch (_) {
      // Treated as unreadable.
    }
    await _reader.discard(path);
    if (!mounted) return;
    setState(() {
      _path = null;
      _empty = text.isEmpty;
    });
    if (text.isNotEmpty) widget.onText(text);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final path = _path;
    if (!_reader.supported) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlinedButton.icon(
          onPressed: _pick,
          icon: const Icon(Icons.image_outlined),
          label: Text(l.chooseScreenshot),
        ),
        if (path != null) ...[
          const Gap(8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 260),
            child: Image.file(
              File(path),
              errorBuilder: (_, _, _) => const Icon(Icons.broken_image),
            ),
          ),
          const Gap(8),
          Text(l.screenshotExplain),
          const Gap(8),
          FilledButton(onPressed: () => _read(path), child: Text(l.readText)),
        ],
        if (_empty) ...[const Gap(8), Text(l.noTextFound)],
      ],
    );
  }
}
