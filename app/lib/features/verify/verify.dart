import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/signed_in.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';

class Contact {
  const Contact(this.name, this.url, this.phone, this.verifiedOn);
  final String name;
  final String url;
  final String? phone;
  final String? verifiedOn;
}

/// A number that has not been checked and dated is dropped, never shown.
List<Contact> parseContacts(String json) => [
  for (final c in (jsonDecode(json) as Map)['contacts'] as List)
    Contact(
      c['name'] as String,
      c['url'] as String,
      c['verifiedOn'] == null ? null : c['phone'] as String?,
      c['verifiedOn'] as String?,
    ),
];

final contactsProvider = FutureProvider(
  (ref) async =>
      parseContacts(await rootBundle.loadString('assets/contacts.json')),
);

/// The list from assets/contacts.json, with a note while any entry is unchecked.
class OfficialContacts extends ConsumerWidget {
  const OfficialContacts({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final contacts = ref.watch(contactsProvider).value ?? const <Contact>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final contact in contacts)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(contact.name),
            subtitle: SelectableText(
              [
                contact.url,
                ?contact.phone,
                if (contact.verifiedOn != null)
                  l.verifiedOn(contact.verifiedOn!),
              ].join('\n'),
            ),
          ),
        if (contacts.any((c) => c.verifiedOn == null))
          Text(l.notVerifiedYet, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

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
        const OfficialContacts(),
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
