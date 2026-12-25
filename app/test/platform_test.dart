import 'package:flutter_test/flutter_test.dart';
import 'package:safelink/core/crash.dart';
import 'package:safelink/features/verify/verify.dart';

void main() {
  test('a telephone number is shown only once it has been checked', () {
    final contacts = parseContacts('''
      {"contacts": [
        {"name": "A", "url": "https://a.test/", "phone": "000", "verifiedOn": null},
        {"name": "B", "url": "https://b.test/", "phone": "111", "verifiedOn": "2026-01-02"}
      ]}
    ''');
    expect(contacts[0].phone, isNull);
    expect(contacts[1].phone, '111');
  });

  test('a crash report never carries the error message', () {
    final report = crashReport(
      StateError('my password is hunter2'),
      StackTrace.fromString('#0      main (package:safelink/main.dart:9:3)\n'),
    );
    expect(report['error'], 'StateError');
    expect(report.toString(), isNot(contains('hunter2')));
    expect(report['frames'], hasLength(1));
  });
}
