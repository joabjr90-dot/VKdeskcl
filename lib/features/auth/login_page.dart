import 'package:flutter/material.dart';

import '../../core/errors.dart';
import '../../core/theme.dart';
import '../../services/services.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();

  bool _registering = false;
  bool _busy = false;
  bool _hidePassword = true;
  String? _error;
  String? _info;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
      _info = null;
    });
    try {
      await action();
    } catch (e) {
      if (mounted) setState(() => _error = friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _submit() async {
    final email = _email.text.trim();
    final name = _name.text.trim();
    if (email.isEmpty ||
        _password.text.length < 6 ||
        (_registering && name.isEmpty)) {
      setState(() => _error =
          'Completa los campos. La contraseña debe tener al menos 6 caracteres.');
      return;
    }
    await _run(() => _registering
        ? Services.auth
            .register(name: name, email: email, password: _password.text)
        : Services.auth.signInWithEmail(email, _password.text));
  }

  Future<void> _google() => _run(() async {
        await Services.auth.signInWithGoogle();
      });

  Future<void> _resetPassword() async {
    final email = _email.text.trim();
    if (email.isEmpty) {
      setState(() => _error = 'Escribe tu correo para enviarte el enlace.');
      return;
    }
    await _run(() async {
      await Services.auth.sendPasswordReset(email);
      if (mounted) {
        setState(() => _info = 'Te enviamos un enlace para restablecer tu contraseña.');
      }
    });
  }

  void _toggleMode() => setState(() {
        _registering = !_registering;
        _error = null;
        _info = null;
      });

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(26),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const _Logo(),
                        const SizedBox(height: 18),
                        const Text(
                          'VK DESK',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          _registering
                              ? 'Crea tu cuenta de empleado'
                              : 'Tu negocio, organizado en un solo lugar',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.muted),
                        ),
                        const SizedBox(height: 26),
                        if (_registering) ...[
                          TextField(
                            controller: _name,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Nombre del empleado',
                              prefixIcon: Icon(Icons.person_outline),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        TextField(
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.email],
                          decoration: const InputDecoration(
                            labelText: 'Correo electrónico',
                            prefixIcon: Icon(Icons.alternate_email),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _password,
                          obscureText: _hidePassword,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _busy ? null : _submit(),
                          decoration: InputDecoration(
                            labelText: 'Contraseña',
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              tooltip: _hidePassword ? 'Mostrar' : 'Ocultar',
                              onPressed: () =>
                                  setState(() => _hidePassword = !_hidePassword),
                              icon: Icon(_hidePassword
                                  ? Icons.visibility
                                  : Icons.visibility_off),
                            ),
                          ),
                        ),
                        if (_error != null) _Banner(_error!, AppColors.danger),
                        if (_info != null) _Banner(_info!, AppColors.mint),
                        const SizedBox(height: 18),
                        FilledButton(
                          onPressed: _busy ? null : _submit,
                          child: _busy
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : Text(_registering ? 'Crear cuenta' : 'Iniciar sesión'),
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: _busy ? null : _google,
                          icon: const Icon(Icons.g_mobiledata, size: 28),
                          label: const Text('Continuar con Google'),
                        ),
                        if (!_registering)
                          TextButton(
                            onPressed: _busy ? null : _resetPassword,
                            child: const Text('¿Olvidaste tu contraseña?'),
                          ),
                        TextButton(
                          onPressed: _busy ? null : _toggleMode,
                          child: Text(_registering
                              ? 'Ya tengo cuenta · Iniciar sesión'
                              : 'Crear cuenta nueva'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) => Center(
        child: Container(
          height: 76,
          width: 76,
          decoration: BoxDecoration(
            color: AppColors.violet.withValues(alpha: .16),
            borderRadius: BorderRadius.circular(24),
          ),
          child: const Icon(
            Icons.dashboard_customize_rounded,
            size: 42,
            color: AppColors.violet,
          ),
        ),
      );
}

class _Banner extends StatelessWidget {
  const _Banner(this.message, this.color);

  final String message;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withValues(alpha: .12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(message, style: TextStyle(color: color)),
        ),
      );
}
