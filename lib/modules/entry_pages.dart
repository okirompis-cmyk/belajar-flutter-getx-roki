import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/controllers/app_controller.dart';
import '../app/routes/app_routes.dart';
import '../core/services/biometric_service.dart';
import '../core/services/notification_service.dart';
import '../data/models/models.dart';

const _brown = Color(0xFF57260F);
const _muted = Color(0xFF795228);
const _border = Color(0xFFDFC386);
const _gold = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFFFFDB6A), Color(0xFFF9A31A)],
);
const _tagline = 'Kelola Penjualan Lebih Mudah & Cepat';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final _progress = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2100),
  );

  @override
  void initState() {
    super.initState();
    _progress.addStatusListener((status) {
      if (status != AnimationStatus.completed || !mounted) return;
      final app = Get.find<AppController>();
      Get.offAllNamed(
        app.currentUser.value == null ? Routes.login : Routes.shell,
      );
    });
    _progress.forward();
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    return _EntrySurface(
      builder: (height) => Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const SizedBox(height: 12),
          AnimatedBuilder(
            animation: _progress,
            child: Image.asset(
              'assets/images/rochis_splash.webp',
              height: (height * .46).clamp(180.0, 400.0),
              semanticLabel: 'ROCHIS Makaroni Keju',
            ),
            builder: (context, artwork) {
              final value = _progress.value;
              final stage = value < .38
                  ? 'Menyiapkan kasir…'
                  : value < .72
                  ? 'Memuat data kasir…'
                  : 'Membuka kasir…';
              return Column(
                children: [
                  Transform.translate(
                    offset: Offset(
                      0,
                      reducedMotion ? 0 : -6 * math.sin(value * math.pi * 2),
                    ),
                    child: artwork,
                  ),
                  const SizedBox(height: 22),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Transform.rotate(
                        angle: reducedMotion
                            ? 0
                            : .25 * math.sin(value * math.pi * 8),
                        child: Image.asset(
                          'assets/images/rochis_loader_macaroni.webp',
                          width: 40,
                          height: 40,
                          excludeFromSemantics: true,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Flexible(
                        child: Text(
                          'Sedang memuat data kasir…\nMenyiapkan Kasir Anda…',
                          style: TextStyle(
                            color: _brown,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Semantics(
                    label: 'Memuat kasir',
                    value: '${(value * 100).floor()}%',
                    child: Container(
                      width: double.infinity,
                      height: 24,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFBEC),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x33B17A24),
                            blurRadius: 12,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: const Color(0xFFF2DEAE),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: value,
                          heightFactor: 1,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: _gold,
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${(value * 100).floor()}% • $stage',
                    style: const TextStyle(color: _muted),
                  ),
                ],
              );
            },
          ),
          const Padding(
            padding: EdgeInsets.only(top: 24),
            child: Text(
              'Kasir ROCHIS • $_tagline\nPT Rochis Kuliner Indonesia',
              textAlign: TextAlign.center,
              style: TextStyle(color: _brown),
            ),
          ),
        ],
      ),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _hidden = true;
  bool _submitting = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_submitting || !_form.currentState!.validate()) return;
    final app = Get.find<AppController>();
    final user = app.auth.login(_email.text, _password.text);
    if (user == null) {
      notifyInApp('Gagal', 'Email atau kata sandi salah');
      return;
    }
    await _signIn(app, () async => user);
  }

  Future<void> _loginWithBiometrics() async {
    final app = Get.find<AppController>();
    await _signIn(app, () async {
      final account = app.auth.biometricUser();
      if (account == null) {
        throw StateError(
          'Masuk dengan kata sandi, lalu aktifkan biometrik di Profil.',
        );
      }
      final verified = await Get.find<BiometricService>().verify(
        'Verifikasi biometrik untuk masuk ke akun Kasir ROCHIS.',
      );
      if (!verified) return null;
      final current = app.auth.biometricUser();
      return current?.id == account.id ? current : null;
    });
  }

  Future<void> _signIn(
    AppController app,
    Future<UserModel?> Function() verify,
  ) async {
    if (_submitting) return;
    FocusScope.of(context).unfocus();
    setState(() => _submitting = true);
    try {
      final user = await verify();
      if (!mounted || user == null) return;
      await app.auth.setCurrentUser(user);
      if (!mounted) return;
      app.currentUser.value = user;
      Get.offAllNamed(Routes.shell);
    } on StateError catch (error) {
      if (mounted) notifyInApp('Gagal', error.message);
    } catch (_) {
      if (mounted)
        notifyInApp('Gagal', 'Tidak dapat masuk. Coba lagi dengan kata sandi.');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  InputDecoration _field(String label, IconData icon, {Widget? suffix}) {
    final outline = OutlineInputBorder(
      borderRadius: BorderRadius.circular(13),
      borderSide: const BorderSide(color: _border),
    );
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: _muted),
      suffixIcon: suffix,
      filled: true,
      fillColor: const Color(0xFFFFFCF2),
      border: outline,
      enabledBorder: outline,
      focusedBorder: outline.copyWith(
        borderSide: const BorderSide(color: _muted, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => _EntrySurface(
    builder: (height) => Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.asset(
          'assets/images/rochis_login.webp',
          height: (height * .30).clamp(136.0, 265.0),
          excludeFromSemantics: true,
        ),
        const Text(
          'Kasir ROCHIS',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFFA23F10),
            fontSize: 36,
            height: 1.05,
            fontWeight: FontWeight.w900,
            shadows: [Shadow(color: Color(0x66EBAB39), offset: Offset(0, 2))],
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          _tagline,
          textAlign: TextAlign.center,
          style: TextStyle(color: _brown),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFAEC),
            border: Border.all(color: const Color(0xFFFFFCF4)),
            borderRadius: BorderRadius.circular(24),
            boxShadow: const [
              BoxShadow(
                color: Color(0x38B8802D),
                blurRadius: 22,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: AutofillGroup(
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Selamat Datang Kembali!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _brown,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Text(
                    'Masuk ke akun kasir Anda',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: _brown),
                  ),
                  const SizedBox(height: 15),
                  TextFormField(
                    controller: _email,
                    enabled: !_submitting,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [
                      AutofillHints.username,
                      AutofillHints.email,
                    ],
                    decoration: _field('Email', Icons.person),
                    validator: (value) => GetUtils.isEmail(value?.trim() ?? '')
                        ? null
                        : 'Masukkan email yang valid',
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _password,
                    enabled: !_submitting,
                    obscureText: _hidden,
                    keyboardType: TextInputType.visiblePassword,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.password],
                    onFieldSubmitted: (_) => _login(),
                    decoration: _field(
                      'Kata sandi',
                      Icons.lock,
                      suffix: IconButton(
                        tooltip: _hidden
                            ? 'Tampilkan kata sandi'
                            : 'Sembunyikan kata sandi',
                        color: _muted,
                        icon: Icon(
                          _hidden
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                        onPressed: () => setState(() => _hidden = !_hidden),
                      ),
                    ),
                    validator: (value) => value == null || value.isEmpty
                        ? 'Masukkan kata sandi'
                        : null,
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton(
                      onPressed: _submitting
                          ? null
                          : () => Get.toNamed(
                              Routes.forgotPassword,
                              arguments: _email.text.trim(),
                            ),
                      style: TextButton.styleFrom(foregroundColor: _muted),
                      child: const Text('Lupa Kata Sandi?'),
                    ),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: _gold,
                      border: Border.all(color: const Color(0xFFD48519)),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x44BD700A),
                          blurRadius: 8,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        foregroundColor: _brown,
                        minimumSize: const Size(0, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      iconAlignment: IconAlignment.end,
                      icon: const Icon(Icons.arrow_forward_rounded),
                      onPressed: _submitting ? null : _login,
                      label: Text(
                        _submitting ? 'MEMBUKA…' : 'MASUK SEKARANG',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: _brown,
            backgroundColor: const Color(0xFFFFF7E1),
            side: const BorderSide(color: _border),
          ),
          onPressed: _submitting ? null : _loginWithBiometrics,
          icon: const Icon(Icons.fingerprint, color: _muted),
          label: const Text(
            'Masuk dengan Sidik Jari',
            textAlign: TextAlign.center,
          ),
        ),
        TextButton(
          onPressed: _submitting ? null : () => Get.toNamed(Routes.register),
          style: TextButton.styleFrom(foregroundColor: _muted),
          child: const Text('Belum punya akun? Daftar'),
        ),
        const Text(
          'PT Rochis Kuliner Indonesia',
          textAlign: TextAlign.center,
          style: TextStyle(color: _muted),
        ),
      ],
    ),
  );
}

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _form = GlobalKey<FormState>();
  late final _email = TextEditingController(
    text: Get.arguments is String ? Get.arguments as String : '',
  );
  final _code = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _reset() async {
    if (_busy || !_form.currentState!.validate()) return;
    final app = Get.find<AppController>();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final reset = await app.auth.resetPassword(
        _email.text,
        _code.text,
        _password.text,
      );
      if (!mounted) return;
      if (reset) {
        if (app.currentUser.value != null && app.auth.currentUser() == null) {
          await app.logout();
          if (!mounted) return;
        }
        Get.offAllNamed(Routes.login);
        notifyInApp(
          'Berhasil',
          'Kata sandi diperbarui. Masuk dengan kata sandi baru.',
        );
      } else {
        setState(() => _error = 'Email atau kode pemulihan tidak valid.');
      }
    } catch (_) {
      if (mounted)
        setState(
          () => _error = 'Kata sandi tidak dapat diperbarui. Coba lagi.',
        );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Lupa Kata Sandi')),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 450),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const Text(
                'Masukkan email akun dan kode pemulihan yang sudah Anda simpan dari Profil. Tanpa kode tersebut, akun lokal tidak bisa direset. Kasir ROCHIS tidak mengirim tautan lewat email.',
              ),
              const SizedBox(height: 16),
              Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    TextFormField(
                      controller: _email,
                      enabled: !_busy,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(labelText: 'Email'),
                      validator: (value) =>
                          GetUtils.isEmail(value?.trim() ?? '')
                          ? null
                          : 'Masukkan email yang valid',
                    ),
                    TextFormField(
                      controller: _code,
                      enabled: !_busy,
                      autocorrect: false,
                      enableSuggestions: false,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Kode pemulihan',
                      ),
                      validator: (value) => (value?.trim().isEmpty ?? true)
                          ? 'Masukkan kode pemulihan'
                          : null,
                    ),
                    TextFormField(
                      controller: _password,
                      enabled: !_busy,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Kata sandi baru',
                      ),
                      validator: (value) => (value?.length ?? 0) < 8
                          ? 'Kata sandi minimal 8 karakter'
                          : null,
                    ),
                    TextFormField(
                      enabled: !_busy,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Ulangi kata sandi baru',
                      ),
                      validator: (value) => value == _password.text
                          ? null
                          : 'Kata sandi tidak sama',
                    ),
                    if (_error case final error?)
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          error,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                    FilledButton(
                      onPressed: _busy ? null : _reset,
                      child: Text(
                        _busy ? 'Menyimpan…' : 'Setel ulang kata sandi',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _EntrySurface extends StatelessWidget {
  const _EntrySurface({required this.builder});
  final Widget Function(double height) builder;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFFFF0CB),
    body: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0, -.23),
          radius: .95,
          colors: [Color(0xFFFFFDF1), Color(0xFFFFF0CC)],
        ),
      ),
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Center(
              child: SizedBox(
                width: 450,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: math.max(0.0, constraints.maxHeight - 30),
                    ),
                    child: builder(constraints.maxHeight),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
