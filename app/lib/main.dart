import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'admin/admin_home_page.dart';

import 'catalog/catalog.dart';
import 'catalog/catalog_page.dart';
import 'design/app_theme.dart';
import 'evaluation/evaluation_home_page.dart';
import 'session/session_client.dart';

void main() => runApp(const MainApp());

class MainApp extends StatelessWidget {
  const MainApp({this.sessionClient, this.catalogLoader, super.key});

  final SessionClient? sessionClient;
  final Future<Catalog> Function()? catalogLoader;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Guía ISO/IEC 29110',
    theme: AppTheme.light,
    home: _SessionGate(
      sessionClient: sessionClient,
      catalogLoader: catalogLoader,
    ),
  );
}

class _SessionGate extends StatefulWidget {
  const _SessionGate({this.sessionClient, this.catalogLoader});

  final SessionClient? sessionClient;
  final Future<Catalog> Function()? catalogLoader;

  @override
  State<_SessionGate> createState() => _SessionGateState();
}

class _SessionGateState extends State<_SessionGate> {
  late final SessionClient client = widget.sessionClient ?? SessionClient();
  SessionData? session;
  int? selectedOrganizationId;
  Catalog? catalog;
  bool loading = true;
  String? error;
  final loginUsername = TextEditingController();
  final loginPassword = TextEditingController();

  @override
  void initState() {
    super.initState();
    _restore();
  }

  @override
  void dispose() {
    loginUsername.dispose();
    loginPassword.dispose();
    if (widget.sessionClient == null) client.close();
    super.dispose();
  }

  Future<void> _restore() async {
    SessionData? saved;
    try {
      saved = await client.restore();
    } catch (_) {
      // La biblioteca pública sigue disponible aunque falle la sesión.
    }
    await _loadCatalog(saved);
  }

  Future<void> _loadCatalog(SessionData? authenticated) async {
    try {
      final loaded =
          await (widget.catalogLoader ??
              () async {
                final bundled = await Catalog.load(rootBundle);
                return bundled.withPublicLibrary();
              })();
      if (!mounted) return;
      setState(() {
        session = authenticated;
        catalog = loaded;
        loading = false;
        error = null;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          loading = false;
          error = 'No se pudo cargar la biblioteca. Inténtalo de nuevo.';
        });
      }
    }
  }

  Future<void> _openAdministration() async {
    final admin = session;
    if (admin == null) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => AdminHomePage(session: admin)),
    );
    if (mounted && session == admin) await _loadCatalog(admin);
  }

  Future<bool> _requestLogin() async {
    if (session != null) return true;
    loginUsername.clear();
    loginPassword.clear();
    var busy = false;
    String? message;
    final authenticated = await showDialog<SessionData>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, update) => AlertDialog(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'ACCESO',
                style: TextStyle(
                  color: AppTheme.green,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 6),
              const Text('Iniciar sesión'),
            ],
          ),
          content: SizedBox(
            width: 380,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ingresa para guardar evaluaciones y consultar tus resultados.',
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: loginUsername,
                    enabled: !busy,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Correo (o usuario anterior)',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: loginPassword,
                    enabled: !busy,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Contraseña',
                      prefixIcon: Icon(Icons.lock_outline),
                    ),
                  ),
                  if (message != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppTheme.danger.withValues(alpha: .08),
                        borderRadius: BorderRadius.circular(3),
                        border: Border.all(
                          color: AppTheme.danger.withValues(alpha: .35),
                        ),
                      ),
                      child: Text(
                        message!,
                        style: const TextStyle(
                          color: AppTheme.danger,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: busy ? null : () => Navigator.pop(dialogContext),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: busy
                  ? null
                  : () async {
                      if (loginUsername.text.trim().isEmpty ||
                          loginPassword.text.isEmpty) {
                        update(
                          () => message = 'Escribe tu correo y contraseña.',
                        );
                        return;
                      }
                      update(() {
                        busy = true;
                        message = null;
                      });
                      try {
                        final result = await client.login(
                          loginUsername.text.trim(),
                          loginPassword.text,
                        );
                        if (dialogContext.mounted) {
                          Navigator.pop(dialogContext, result);
                        }
                      } on SessionException catch (failure) {
                        if (dialogContext.mounted) {
                          update(() {
                            busy = false;
                            message = failure.message;
                          });
                        }
                      } catch (_) {
                        if (dialogContext.mounted) {
                          update(() {
                            busy = false;
                            message =
                                'No se pudo conectar. Inténtalo de nuevo.';
                          });
                        }
                      }
                    },
              child: Text(busy ? 'Ingresando…' : 'Ingresar'),
            ),
          ],
        ),
      ),
    );
    loginPassword.clear();
    if (!mounted || authenticated == null) return false;
    setState(() => session = authenticated);
    return true;
  }

  Future<void> _logout() async {
    try {
      await client.logout(session!);
      if (!mounted) return;
      setState(() {
        session = null;
        selectedOrganizationId = null;
      });
    } on SessionException catch (failure) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(failure.message)));
      }
    }
  }

  Future<void> _openEvaluations([String? partCode]) async {
    if (!await _requestLogin() || !mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EvaluationHomePage(
          session: session!,
          initialOrganizationId: selectedOrganizationId,
          onOrganizationSelected: (id) => selectedOrganizationId = id,
          partCodeToEvaluate: partCode,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (catalog == null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(error ?? 'No se pudo cargar la biblioteca.'),
              TextButton(
                onPressed: () {
                  setState(() => loading = true);
                  _restore();
                },
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }
    return CatalogPage(
      catalog: catalog!,
      sessionName: session?.displayName,
      sessionRole: session?.role,
      onLogin: session == null ? () => _requestLogin() : null,
      onLogout: session == null ? null : _logout,
      onEvaluations: () => _openEvaluations(),
      onEvaluatePart: _openEvaluations,
      onAdministration: session?.role == 'administrator'
          ? _openAdministration
          : null,
    );
  }
}
