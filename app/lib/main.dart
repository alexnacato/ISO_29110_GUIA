import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'catalog/catalog.dart';
import 'admin/user_admin_page.dart';
import 'admin/content_client.dart';
import 'catalog/catalog_page.dart';
import 'evaluation/evaluation_home_page.dart';
import 'design/app_theme.dart';
import 'session/login_page.dart';
import 'session/session_client.dart';

void main() => runApp(const MainApp());

class MainApp extends StatelessWidget {
  const MainApp({
    this.sessionClient,
    this.catalogLoader,
    this.contentClient,
    super.key,
  });

  final SessionClient? sessionClient;
  final Future<Catalog> Function()? catalogLoader;
  final ContentClient? contentClient;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Guía ISO/IEC 29110',
    theme: AppTheme.light,
    home: _SessionGate(
      sessionClient: sessionClient,
      catalogLoader: catalogLoader,
      contentClient: contentClient,
    ),
  );
}

class _SessionGate extends StatefulWidget {
  const _SessionGate({
    this.sessionClient,
    this.catalogLoader,
    this.contentClient,
  });

  final SessionClient? sessionClient;
  final Future<Catalog> Function()? catalogLoader;
  final ContentClient? contentClient;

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

  @override
  void initState() {
    super.initState();
    _restore();
  }

  @override
  void dispose() {
    if (widget.sessionClient == null) client.close();
    super.dispose();
  }

  Future<void> _restore() async {
    try {
      final saved = await client.restore();
      if (saved == null) {
        if (mounted) setState(() => loading = false);
      } else {
        await _loadCatalog(saved);
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          loading = false;
          error = 'No se pudo conectar con el servicio. Inténtalo de nuevo.';
        });
      }
    }
  }

  Future<void> _login(String username, String password) async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final authenticated = await client.login(username, password);
      await _loadCatalog(authenticated);
    } on SessionException catch (failure) {
      if (mounted) {
        setState(() {
          loading = false;
          error = failure.message;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          loading = false;
          error = 'No se pudo cargar la biblioteca. Inténtalo de nuevo.';
        });
      }
    }
  }

  Future<void> _loadCatalog(SessionData authenticated) async {
    var loaded =
        await (widget.catalogLoader ?? () => Catalog.load(rootBundle))();
    if (widget.catalogLoader == null || widget.contentClient != null) {
      final source = widget.contentClient ?? ContentClient();
      try {
        final families = await source.families();
        final parts = await source.parts();
        loaded = loaded.withContent(families, parts);
      } finally {
        if (widget.contentClient == null) source.close();
      }
    }
    if (!mounted) return;
    setState(() {
      session = authenticated;
      catalog = loaded;
      loading = false;
      error = null;
    });
  }

  Future<void> _logout() async {
    try {
      await client.logout(session!);
      if (!mounted) return;
      setState(() {
        session = null;
        catalog = null;
        selectedOrganizationId = null;
      });
    } on SessionException catch (failure) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(failure.message)));
      }
    }
  }

  void _openEvaluations([String? partCode]) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => EvaluationHomePage(
        session: session!,
        catalog: catalog,
        initialOrganizationId: selectedOrganizationId,
        onOrganizationSelected: (id) => selectedOrganizationId = id,
        partCodeToEvaluate: partCode,
      ),
    ),
  );

  Future<void> _openAdministration() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => UserAdminPage(
          session: session!,
          catalog: catalog,
          contentClient: widget.contentClient,
        ),
      ),
    );
    if (mounted && session != null) await _loadCatalog(session!);
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (session == null || catalog == null) {
      return LoginPage(onLogin: _login, error: error);
    }
    return CatalogPage(
      catalog: catalog!,
      onLogout: _logout,
      onEvaluations: () => _openEvaluations(),
      onEvaluatePart: _openEvaluations,
      onAdministration: session!.role == 'administrator'
          ? _openAdministration
          : null,
    );
  }
}
