import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/signed_in.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';

/// Addresses come from the specification (20.3). No telephone numbers are
/// listed until each has been independently verified and dated.
const officialSites = {
  'Sri Lanka CERT': 'https://cert.gov.lk/',
  'Central Bank of Sri Lanka': 'https://www.cbsl.gov.lk/',
};

/// Out-of-band verification guidance and the optional family phrase.
class VerifyScreen extends ConsumerStatefulWidget {
  const VerifyScreen({super.key});

  @override
  ConsumerState<VerifyScreen> createState() => _VerifyState();
}

class _VerifyState extends ConsumerState<VerifyScreen> {
  final _phrase = TextEditingController();
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    ref.read(secretsProvider).read('familyPhrase').then((value) {
      if (mounted && value != null) _phrase.text = value;
    });
  }

  @override
  void dispose() {
    _phrase.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SimplePage(
      title: l.verifyIdentity,
      children: [
        Text(l.verifyExplain),
        Heading(l.officialSites),
        for (final site in officialSites.entries)
          ListTile(title: Text(site.key), subtitle: SelectableText(site.value)),
        Text(l.notVerifiedYet, style: Theme.of(context).textTheme.bodySmall),
        Heading(l.familyPhrase),
        Text(l.familyPhraseExplain),
        const Gap(),
        TextField(
          controller: _phrase,
          obscureText: !_visible,
          enableSuggestions: false,
          autocorrect: false,
          decoration: InputDecoration(
            labelText: l.familyPhrase,
            suffixIcon: IconButton(
              tooltip: l.show,
              icon: Icon(_visible ? Icons.visibility_off : Icons.visibility),
              onPressed: () => setState(() => _visible = !_visible),
            ),
          ),
        ),
        const Gap(),
        FilledButton(
          onPressed: () async {
            final messenger = ScaffoldMessenger.of(context);
            final value = _phrase.text.trim();
            await ref
                .read(secretsProvider)
                .write('familyPhrase', value.isEmpty ? null : value);
            messenger.showSnackBar(SnackBar(content: Text(l.saved)));
          },
          child: Text(l.save),
        ),
      ],
    );
  }
}
