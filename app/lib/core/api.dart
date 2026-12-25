import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'content_safety.dart';

/// Set with --dart-define=API_URL=https://... for anything but local development.
const _configuredUrl = String.fromEnvironment('API_URL');

String get apiUrl {
  if (_configuredUrl.isNotEmpty) return _configuredUrl;
  if (kReleaseMode) throw StateError('API_URL must be set for release builds');
  // The Android emulator reaches the development machine on 10.0.2.2.
  final host = defaultTargetPlatform == TargetPlatform.android
      ? '10.0.2.2'
      : 'localhost';
  return 'http://$host:3000/api/v1';
}

abstract interface class TokenStore {
  Future<String?> read(String key);
  Future<void> write(String key, String? value);
}

/// Keychain on iOS, Keystore-backed storage on Android.
class SecureTokenStore implements TokenStore {
  const SecureTokenStore();
  static const _storage = FlutterSecureStorage();

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String? value) => value == null
      ? _storage.delete(key: key)
      : _storage.write(key: key, value: value);
}

class SignedOutException implements Exception {}

class OfflineException implements Exception {}

class OutdatedException implements Exception {}

class Api {
  Api(this._tokens, {Dio? dio}) : _dio = dio ?? Dio() {
    _dio.options
      ..baseUrl = apiUrl
      ..connectTimeout = const Duration(seconds: 8)
      ..receiveTimeout = const Duration(seconds: 15);
  }

  final Dio _dio;
  final TokenStore _tokens;
  Future<bool>? _refreshing;

  Future<bool> get signedIn async => await _tokens.read('refresh') != null;

  Future<void> register(String email, String password, String language) =>
      _send(
        'POST',
        '/auth/register',
        data: {'email': email, 'password': password, 'language': language},
        auth: false,
      );

  Future<void> verify(String email, String password, String code) => _send(
    'POST',
    '/auth/verify',
    data: {'email': email, 'password': password, 'code': code},
    auth: false,
  );

  /// False when the account also needs a [code] from two-step sign-in.
  Future<bool> login(String email, String password, [String? code]) async {
    final body = await _send(
      'POST',
      '/auth/login',
      data: {
        'email': email,
        'password': password,
        'code': ?code,
        'deviceName': switch (defaultTargetPlatform) {
          TargetPlatform.android => 'Android',
          TargetPlatform.iOS => 'iPhone or iPad',
          TargetPlatform.windows => 'Windows',
          final other => other.name,
        },
      },
      auth: false,
    );
    final tokens = body as Map<String, dynamic>;
    if (tokens['twoStepRequired'] == true) return false;
    await _keep(tokens);
    return true;
  }

  Future<({bool enabled, int backupCodesLeft})> twoStep() async {
    final body = await _send('GET', '/security/two-step') as Map;
    return (
      enabled: body['enabled'] as bool,
      backupCodesLeft: body['backupCodesLeft'] as int,
    );
  }

  /// Returns the key to type into an authenticator app.
  Future<String> setUpTwoStep(String password) async =>
      (await _send(
                'POST',
                '/security/two-step/setup',
                data: {'password': password},
              )
              as Map)['secret']
          as String;

  /// Returns the backup codes.
  Future<List<String>> enableTwoStep(String code) async =>
      ((await _send('POST', '/security/two-step/enable', data: {'code': code})
                  as Map)['backupCodes']
              as List)
          .cast<String>();

  Future<void> disableTwoStep(String password, String code) => _send(
    'POST',
    '/security/two-step/disable',
    data: {'password': password, 'code': code},
  );

  Future<List<Map<String, dynamic>>> crashReports() =>
      _list('/admin/crash-reports');

  Future<void> reportCrash(Map<String, Object> report) =>
      _send('POST', '/crash-reports', data: report, auth: false);

  Future<void> logout() async {
    try {
      await _send('POST', '/auth/logout');
    } on Exception {
      // The local sign-out below must happen even when the server is unreachable.
    }
    await _clear();
  }

  /// Creates, answers and evaluates one assessment.
  Future<Map<String, dynamic>> analyse({
    required String action,
    required String protocolVersion,
    required Map<String, String> answers,
    required String language,
  }) async {
    final created =
        await _send('POST', '/assessments', data: {'action': action})
            as Map<String, dynamic>;
    final id = created['id'] as String;
    if (created['protocolVersion'] != protocolVersion) {
      throw OutdatedException();
    }
    await _send(
      'POST',
      '/assessments/$id/answers',
      data: {
        'answers': [
          for (final e in answers.entries)
            {'questionId': e.key, 'optionId': e.value},
        ],
      },
    );
    final done =
        await _send('POST', '/assessments/$id/evaluate?lang=$language')
            as Map<String, dynamic>;
    return {...done['result'] as Map<String, dynamic>, 'assessmentId': id};
  }

  Future<String> assessmentAction(String id) async =>
      (await _send('GET', '/assessments/$id') as Map)['action'] as String;

  Future<List<Map<String, dynamic>>> circles() => _list('/circles');

  Future<void> createCircle(String name, String displayName) => _send(
    'POST',
    '/circles',
    data: {'name': name, 'displayName': displayName},
  );

  Future<String> invite(String circleId) async =>
      (await _send('POST', '/circles/$circleId/invitations') as Map)['code']
          as String;

  Future<Map<String, dynamic>> invitation(String code) async =>
      await _send('GET', '/invitations/${Uri.encodeComponent(code)}')
          as Map<String, dynamic>;

  Future<void> accept(String code, String displayName) => _send(
    'POST',
    '/invitations/${Uri.encodeComponent(code)}/accept',
    data: {'displayName': displayName},
  );

  Future<void> decline(String code) =>
      _send('POST', '/invitations/${Uri.encodeComponent(code)}/decline');

  Future<void> removeMember(String circleId, String userId) =>
      _send('DELETE', '/circles/$circleId/members/$userId');

  Future<void> deleteCircle(String circleId) =>
      _send('DELETE', '/circles/$circleId');

  Future<Map<String, dynamic>> previewShare(
    String assessmentId,
    Map<String, Object> share,
    String language,
  ) async =>
      await _send(
            'POST',
            '/assessments/$assessmentId/share-preview?lang=$language',
            data: share,
          )
          as Map<String, dynamic>;

  /// [requestKey] is reused on retry, so one confirmation shares only once.
  Future<void> share(
    String assessmentId,
    Map<String, Object> share,
    String requestKey,
  ) => _send(
    'POST',
    '/assessments/$assessmentId/share-review',
    data: share,
    requestKey: requestKey,
  );

  Future<Map<String, dynamic>> previewAnalysisShare(
    String analysisId,
    Map<String, Object> share,
    String language,
  ) async =>
      await _send(
            'POST',
            '/threat-analysis/$analysisId/share-preview?lang=$language',
            data: share,
          )
          as Map<String, dynamic>;

  Future<void> shareAnalysis(
    String analysisId,
    Map<String, Object> share,
    String requestKey,
  ) => _send(
    'POST',
    '/threat-analysis/$analysisId/share-review',
    data: share,
    requestKey: requestKey,
  );

  /// The check's result, raised if the message or link calls for it.
  Future<Map<String, dynamic>> addEvidence(
    String assessmentId,
    String analysisId,
    String language,
  ) async =>
      await _send(
            'POST',
            '/assessments/$assessmentId/evidence?lang=$language',
            data: {'analysisId': analysisId},
          )
          as Map<String, dynamic>;

  Future<Map<String, dynamic>> previewRecoveryShare(
    String guideId,
    Map<String, Object> share,
    String language,
  ) async =>
      await _send(
            'POST',
            '/recovery/$guideId/share-preview?lang=$language',
            data: share,
          )
          as Map<String, dynamic>;

  Future<void> shareRecovery(
    String guideId,
    Map<String, Object> share,
    String requestKey,
  ) => _send(
    'POST',
    '/recovery/$guideId/share-review',
    data: share,
    requestKey: requestKey,
  );

  Future<void> setMuted(List<String> types) =>
      _send('PATCH', '/users/me', data: {'mutedNotifications': types});

  Future<List<Map<String, dynamic>>> pendingReports() =>
      _list('/moderation/reports');

  Future<void> decideReport(String id, bool approve, int days) => _send(
    'POST',
    '/moderation/reports/$id/decision',
    data: {'decision': approve ? 'approve' : 'reject', 'expiresInDays': days},
  );

  Future<List<Map<String, dynamic>>> indicators() =>
      _list('/moderation/indicators');

  Future<void> withdrawIndicator(String id) =>
      _send('DELETE', '/moderation/indicators/$id');

  Future<List<Map<String, dynamic>>> inbox(String language) =>
      _list('/reviews/inbox?lang=$language');

  Future<List<Map<String, dynamic>>> outbox(String language) =>
      _list('/reviews/outbox?lang=$language');

  Future<Map<String, dynamic>> review(String id, String language) async =>
      await _send('GET', '/reviews/$id?lang=$language') as Map<String, dynamic>;

  Future<void> respond(
    String id,
    String verdict,
    String message,
    String requestKey,
  ) => _send(
    'POST',
    '/reviews/$id/responses',
    data: {'verdict': verdict, 'message': message},
    requestKey: requestKey,
  );

  Future<void> revokeShare(String id) => _send('DELETE', '/reviews/$id');

  Future<void> forgotPassword(String email) => _send(
    'POST',
    '/auth/password/forgot',
    data: {'email': email},
    auth: false,
  );

  Future<void> resetPassword(String email, String code, String password) =>
      _send(
        'POST',
        '/auth/password/reset',
        data: {'email': email, 'code': code, 'password': password},
        auth: false,
      );

  Future<Map<String, dynamic>> me() async =>
      await _send('GET', '/users/me') as Map<String, dynamic>;

  Future<void> setHistory(bool enabled) =>
      _send('PATCH', '/users/me', data: {'historyEnabled': enabled});

  Future<List<Map<String, dynamic>>> history() => _list('/assessments');

  Future<Map<String, dynamic>> pastResult(String id, String language) async {
    final body = await _send('GET', '/assessments/$id?lang=$language') as Map;
    return {...body['result'] as Map<String, dynamic>, 'assessmentId': id};
  }

  Future<void> deleteCheck(String id) => _send('DELETE', '/assessments/$id');

  Future<Object?> exportData() async => await _send('POST', '/privacy/export');

  Future<void> deleteAccount(String password) async {
    await _send('POST', '/privacy/deletion', data: {'password': password});
    await _clear();
  }

  Future<List<Map<String, dynamic>>> recoveryCases() =>
      _list('/recovery/cases');

  Future<String> openRecoveryCase(String guideId) async {
    final body = await _send(
      'POST',
      '/recovery/cases',
      data: {'guideId': guideId},
    );
    return (body as Map)['id'] as String;
  }

  Future<void> setRecoveryStep(String caseId, int step, bool done) => _send(
    'PATCH',
    '/recovery/cases/$caseId/steps/$step',
    data: {'done': done},
  );

  Future<List<Map<String, dynamic>>> lessonProgress() =>
      _list('/learning/progress');

  Future<void> saveLessonProgress(String lessonId) =>
      _send('POST', '/learning/progress', data: {'lessonId': lessonId});

  Future<void> deleteProgressBackup() async {
    await _send('DELETE', '/recovery/cases');
    await _send('DELETE', '/learning/progress');
  }

  Future<List<Map<String, dynamic>>> securityEvents() =>
      _list('/security/events');

  Future<void> signOutOthers() => _send('POST', '/security/sign-out-others');

  Future<List<Map<String, dynamic>>> notifications() => _list('/notifications');

  Future<void> markRead(String id) => _send('POST', '/notifications/$id/read');

  Future<void> report(String url, String category, String note) => _send(
    'POST',
    '/threat-reports',
    data: {'url': url, 'category': category, 'note': note, 'consent': true},
  );

  Future<List<Map<String, dynamic>>> myReports() =>
      _list('/threat-reports/mine');

  /// Uploads a picture to a short-lived signed address and returns its id.
  Future<String> upload(Uint8List bytes, String mime) async {
    final ticket =
        await _send(
              'POST',
              '/uploads/presign',
              data: {'mime': mime, 'size': bytes.length},
            )
            as Map;
    try {
      await _dio.put<void>(
        ticket['uploadUrl'] as String,
        data: Stream.fromIterable([bytes]),
        options: Options(
          contentType: mime,
          headers: {Headers.contentLengthHeader: bytes.length},
        ),
      );
    } on DioException catch (e) {
      if (e.response == null) throw OfflineException();
      rethrow;
    }
    return ticket['id'] as String;
  }

  /// Turns a signed path from the server into an address to load.
  String fileUrl(String path) => '$apiUrl$path';

  Future<List<String>> alertRecipients(String circleId) async {
    final body = await _send('GET', '/circles/$circleId/alerts') as Map;
    return List<String>.from(body['recipientIds'] as List);
  }

  Future<void> setAlertRecipients(String circleId, List<String> ids) =>
      _send('PUT', '/circles/$circleId/alerts', data: {'recipientIds': ids});

  Future<void> askSupport(String topic, String message) =>
      _send('POST', '/support', data: {'topic': topic, 'message': message});

  Future<List<Map<String, dynamic>>> mySupport() => _list('/support/mine');

  Future<List<Map<String, dynamic>>> openSupport() => _list('/admin/support');

  Future<void> replySupport(String id, String reply) =>
      _send('POST', '/admin/support/$id/reply', data: {'reply': reply});

  Future<void> addIndicator(String url, int days) => _send(
    'POST',
    '/moderation/indicators',
    data: {'url': url, 'expiresInDays': days},
  );

  Future<void> registerPush({
    required String token,
    required String language,
    required (int, int)? quiet,
    required int utcOffset,
  }) => _send(
    'PUT',
    '/push/device',
    data: {
      'token': token,
      'language': language,
      if (quiet != null) 'quietFrom': quiet.$1,
      if (quiet != null) 'quietTo': quiet.$2,
      'utcOffset': utcOffset,
    },
  );

  Future<void> removePush() => _send('DELETE', '/push/device');

  Future<List<Map<String, dynamic>>> _list(String path) async => [
    for (final item in await _send('GET', path) as List)
      item as Map<String, dynamic>,
  ];

  Future<Map<String, dynamic>> analyseContent(
    String content,
    String language,
  ) async {
    final link = looksLikeLink(content);
    return await _send(
          'POST',
          '/threat-analysis/${link ? 'url' : 'text'}?lang=$language',
          data: {link ? 'url' : 'text': content},
        )
        as Map<String, dynamic>;
  }

  Future<void> sendFeedback(String id, {required bool right}) => _send(
    'POST',
    '/threat-analysis/$id/feedback',
    data: {'verdict': right ? 'helpful' : 'wrong'},
  );

  Future<List<Map<String, dynamic>>> devices() async => [
    for (final d in await _send('GET', '/devices') as List)
      d as Map<String, dynamic>,
  ];

  Future<void> revokeDevice(String id) => _send('DELETE', '/devices/$id');

  Future<dynamic> _send(
    String method,
    String path, {
    Object? data,
    bool auth = true,
    bool retried = false,
    String? requestKey,
  }) async {
    final access = auth ? await _tokens.read('access') : null;
    if (auth && access == null) throw SignedOutException();
    try {
      final response = await _dio.request<dynamic>(
        path,
        data: data,
        options: Options(
          method: method,
          headers: {
            if (access != null) 'Authorization': 'Bearer $access',
            'Idempotency-Key': ?requestKey,
          },
        ),
      );
      return response.data;
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == null || status >= 500) throw OfflineException();
      if (auth && status == 401) {
        if (!retried && await _refresh()) {
          return _send(
            method,
            path,
            data: data,
            retried: true,
            requestKey: requestKey,
          );
        }
        throw SignedOutException();
      }
      rethrow;
    }
  }

  /// Shared between concurrent requests: using a refresh token twice would
  /// look like theft to the server and end the session.
  Future<bool> _refresh() =>
      _refreshing ??= _rotate().whenComplete(() => _refreshing = null);

  Future<bool> _rotate() async {
    final refresh = await _tokens.read('refresh');
    if (refresh == null) return false;
    try {
      final body = await _send(
        'POST',
        '/auth/refresh',
        data: {'refreshToken': refresh},
        auth: false,
      );
      await _keep(body as Map<String, dynamic>);
      return true;
    } on DioException {
      await _clear();
      return false;
    }
  }

  Future<void> _keep(Map<String, dynamic> body) async {
    await _tokens.write('access', body['accessToken'] as String);
    await _tokens.write('refresh', body['refreshToken'] as String);
  }

  Future<void> _clear() async {
    await _tokens.write('access', null);
    await _tokens.write('refresh', null);
  }
}
