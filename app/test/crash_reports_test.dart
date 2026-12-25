import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safelink/core/api.dart';
import 'package:safelink/core/providers.dart';
import 'package:safelink/features/admin/crash_reports.dart';
import 'package:safelink/l10n/app_localizations.dart';

class _NoTokens implements TokenStore {
  @override
  Future<String?> read(String key) async => null;

  @override
  Future<void> write(String key, String? value) async {}
}

class _Api extends Api {
  _Api(this.reports) : super(_NoTokens());

  final List<Map<String, dynamic>> reports;

  @override
  Future<List<Map<String, dynamic>>> crashReports() async => reports;
}

Future<void> _show(WidgetTester tester, List<Map<String, dynamic>> reports) =>
    tester.pumpWidget(
      ProviderScope(
        overrides: [apiProvider.overrideWithValue(_Api(reports))],
        child: const MaterialApp(
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: CrashReportsScreen(),
        ),
      ),
    );

void main() {
  testWidgets('a report opens to show where the error happened', (
    tester,
  ) async {
    await _show(tester, [
      {
        'error': 'StateError',
        'stack': '#0      main (package:safelink/main.dart:9:3)',
        'appVersion': '1.0.0',
        'platform': 'android',
        'createdAt': '2026-12-25T10:00:00.000Z',
      },
    ]);
    await tester.pumpAndSettle();
    expect(find.text('android · 1.0.0 · 2026-12-25'), findsOneWidget);
    await tester.tap(find.text('StateError'));
    await tester.pumpAndSettle();
    expect(find.textContaining('main.dart:9:3'), findsOneWidget);
  });

  testWidgets('says so when there are none', (tester) async {
    await _show(tester, []);
    await tester.pumpAndSettle();
    expect(find.text('No crash reports yet.'), findsOneWidget);
  });
}
