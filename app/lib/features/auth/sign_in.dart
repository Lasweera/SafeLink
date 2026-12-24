import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api.dart';
import '../../core/app_lock.dart';
import '../../core/providers.dart';
import '../../core/push.dart';
import '../../core/signed_in.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../circle/common.dart';

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInState();
}

class _SignInState extends ConsumerState<SignInScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _code = TextEditingController();
  bool _creating = false;
  bool _verifying = false;
  bool _secondStep = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _signedIn() async {
    if (!mounted) return;
    await ref.read(storeProvider).setBackup(false);
    await forgetPush(ref.read(storeProvider), ref.read(pushProvider));
    await _offerLock();
    if (!mounted) return;
    ref.read(sessionProvider.notifier).changed();
    context.pop();
  }

  /// Asked once, after the first sign-in on this phone (ONB-05).
  Future<void> _offerLock() async {
    final store = ref.read(storeProvider);
    if (store.appLock || store.lockOffered) return;
    await store.setLockOffered();
    if (!mounted) return;
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (!await confirm(context, l.offerLock, l.turnOn) || !mounted) return;
    if (await ref.read(authenticatorProvider).authenticate(l.appLock)) {
      await store.setAppLock(true);
    } else {
      messenger.showSnackBar(SnackBar(content: Text(l.appLockUnavailable)));
    }
  }

  Future<void> _submit() async {
    final l = AppLocalizations.of(context);
    final api = ref.read(apiProvider);
    final email = _email.text.trim();
    final password = _password.text;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (_verifying) {
        await api.verify(email, password, _code.text.trim());
        await api.login(email, password);
        await _signedIn();
      } else if (_creating) {
        await api.register(email, password, ref.read(languageProvider));
        if (mounted) setState(() => _verifying = true);
      } else {
        final done = await api.login(
          email,
          password,
          _secondStep ? _code.text.trim() : null,
        );
        if (done) {
          await _signedIn();
        } else if (mounted) {
          setState(() => _secondStep = true);
        }
      }
    } on OfflineException {
      if (mounted) setState(() => _error = l.errorOffline);
    } catch (_) {
      if (mounted) {
        setState(() => _error = _secondStep ? l.twoStepWrong : l.errorFields);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final title = _creating ? l.createAccount : l.signIn;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: PageBody(
        children: [
          TextField(
            controller: _email,
            enabled: !_verifying && !_secondStep,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            decoration: InputDecoration(labelText: l.email),
          ),
          const Gap(),
          TextField(
            controller: _password,
            enabled: !_verifying && !_secondStep,
            obscureText: true,
            decoration: InputDecoration(labelText: l.password),
          ),
          const Gap(),
          if (_verifying) ...[
            TextField(
              controller: _code,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: l.verificationCode),
            ),
            const Gap(),
          ],
          if (_secondStep) ...[
            TextField(
              controller: _code,
              autocorrect: false,
              decoration: InputDecoration(labelText: l.codeOrBackup),
            ),
            const Gap(),
          ],
          if (_creating) ...[Text(l.privacyNotice), const Gap()],
          if (_error != null) ...[
            Semantics(liveRegion: true, child: Text(_error!)),
            const Gap(),
          ],
          FilledButton(
            onPressed: _busy ? null : _submit,
            child: Text(_verifying ? l.verify : title),
          ),
          if (!_verifying && !_creating && !_secondStep)
            TextButton(
              onPressed: () => context.push('/reset-password'),
              child: Text(l.forgotPassword),
            ),
          if (!_verifying && !_secondStep)
            TextButton(
              onPressed: () => setState(() => _creating = !_creating),
              child: Text(_creating ? l.signIn : l.createAccount),
            ),
        ],
      ),
    );
  }
}

class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  ConsumerState<ResetPasswordScreen> createState() => _ResetState();
}

class _ResetState extends ConsumerState<ResetPasswordScreen> {
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _password = TextEditingController();
  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final api = ref.read(apiProvider);
    final email = _email.text.trim();
    if (!_sent) {
      if (await attempt(context, () => api.forgotPassword(email)) && mounted) {
        setState(() => _sent = true);
      }
      return;
    }
    final ok = await attempt(
      context,
      () => api.resetPassword(email, _code.text.trim(), _password.text),
    );
    if (!ok || !mounted) return;
    messenger.showSnackBar(SnackBar(content: Text(l.passwordChanged)));
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SimplePage(
      title: l.resetPassword,
      children: [
        TextField(
          controller: _email,
          enabled: !_sent,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(labelText: l.email),
        ),
        const Gap(),
        if (_sent) ...[
          TextField(
            controller: _code,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: l.verificationCode),
          ),
          const Gap(),
          TextField(
            controller: _password,
            obscureText: true,
            decoration: InputDecoration(labelText: l.newPassword),
          ),
          const Gap(),
        ],
        FilledButton(
          onPressed: _submit,
          child: Text(_sent ? l.resetPassword : l.sendCode),
        ),
      ],
    );
  }
}
