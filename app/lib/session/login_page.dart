import 'package:flutter/material.dart';

import '../design/app_theme.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({
    required this.onLogin,
    this.busy = false,
    this.error,
    super.key,
  });

  final Future<void> Function(String username, String password) onLogin;
  final bool busy;
  final String? error;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final formKey = GlobalKey<FormState>();
  final username = TextEditingController();
  final password = TextEditingController();
  bool showPassword = false;

  @override
  void dispose() {
    username.dispose();
    password.dispose();
    super.dispose();
  }

  void _submit() {
    if (widget.busy || !formKey.currentState!.validate()) return;
    widget.onLogin(username.text.trim(), password.text);
  }

  Widget _brandPanel(bool compact, {bool fill = false}) => Container(
    width: double.infinity,
    height: compact && !fill ? 260 : null,
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF123F4B), Color(0xFF075E68)],
      ),
    ),
    child: Stack(
      children: [
        Positioned(
          right: compact ? -54 : -100,
          bottom: compact ? -130 : -100,
          child: Container(
            width: compact ? 250 : 400,
            height: compact ? 250 : 400,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: .13),
                width: 48,
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.all(compact ? 26 : 56),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.layers_outlined,
                    color: Color(0xFFF0C470),
                    size: 27,
                  ),
                  SizedBox(width: 10),
                  Text(
                    'ISO/IEC 29110',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              SizedBox(height: compact ? 24 : 72),
              Text(
                'Del estándar a la práctica.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: compact ? 27 : 40,
                  fontWeight: FontWeight.w700,
                  height: 1.16,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Consulta las partes de la guía, documenta evaluaciones y sigue el avance de tu organización.',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: .83),
                  fontSize: compact ? 14 : 16,
                  height: 1.55,
                ),
              ),
              if (!compact) ...[
                const SizedBox(height: 52),
                const _BrandFeature(
                  Icons.menu_book_outlined,
                  'Biblioteca de normas',
                ),
                const SizedBox(height: 16),
                const _BrandFeature(
                  Icons.fact_check_outlined,
                  'Evaluaciones con evidencia',
                ),
                const SizedBox(height: 16),
                const _BrandFeature(
                  Icons.insights_outlined,
                  'Resultados y reportes',
                ),
              ],
            ],
          ),
        ),
      ],
    ),
  );

  Widget _form() => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 28),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 430),
        child: AutofillGroup(
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'ACCESO AL SISTEMA',
                  style: TextStyle(
                    color: AppTheme.teal,
                    letterSpacing: 1.5,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 11),
                Text(
                  'Iniciar sesión',
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                const SizedBox(height: 9),
                Text(
                  'Ingresa con tu cuenta para continuar.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 30),
                TextFormField(
                  controller: username,
                  decoration: const InputDecoration(
                    labelText: 'Usuario',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  autofillHints: const [AutofillHints.username],
                  textInputAction: TextInputAction.next,
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Escribe tu usuario.'
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: password,
                  decoration: InputDecoration(
                    labelText: 'Contraseña',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      tooltip: showPassword
                          ? 'Ocultar contraseña'
                          : 'Mostrar contraseña',
                      icon: Icon(
                        showPassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                      onPressed: () =>
                          setState(() => showPassword = !showPassword),
                    ),
                  ),
                  autofillHints: const [AutofillHints.password],
                  obscureText: !showPassword,
                  onFieldSubmitted: (_) => _submit(),
                  validator: (value) => value == null || value.isEmpty
                      ? 'Escribe tu contraseña.'
                      : null,
                ),
                if (widget.error != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.errorContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.error_outline,
                          color: Theme.of(context).colorScheme.onErrorContainer,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            widget.error!,
                            style: TextStyle(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onErrorContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 25),
                SizedBox(
                  height: 52,
                  child: FilledButton.icon(
                    onPressed: widget.busy ? null : _submit,
                    icon: const Icon(Icons.arrow_forward),
                    label: Text(widget.busy ? 'Ingresando…' : 'Ingresar'),
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  'Proyecto académico · Aseguramiento de la Calidad de Software',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: AppTheme.ink.withValues(alpha: .65)),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    body: LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 700) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 9,
                child: _brandPanel(constraints.maxHeight < 730, fill: true),
              ),
              Expanded(flex: 11, child: _form()),
            ],
          );
        }
        return SingleChildScrollView(
          child: Column(children: [_brandPanel(true), _form()]),
        );
      },
    ),
  );
}

class _BrandFeature extends StatelessWidget {
  const _BrandFeature(this.icon, this.label);

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, color: const Color(0xFFF0C470), size: 20),
      const SizedBox(width: 12),
      Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    ],
  );
}
