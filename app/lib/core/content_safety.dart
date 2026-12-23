final _link = RegExp(
  r'(?:https?://|www\.)\S+|\b(?:[a-z0-9-]+\.)+[a-z]{2,}(?:/\S*)?',
  caseSensitive: false,
);
// Four or more digits, allowing the spaces and dashes of card numbers.
final _number = RegExp(r'\d(?:[ -]?\d){3,}');

/// Hides codes, card and account numbers before anything leaves the phone.
/// Links are left alone, because their form is what gets checked.
String redact(String text) => text.splitMapJoin(
  _link,
  onMatch: (m) => m[0]!,
  onNonMatch: (s) => s.replaceAll(_number, '••••'),
);

/// A single token that is only a link.
bool looksLikeLink(String content) => _link.stringMatch(content) == content;
