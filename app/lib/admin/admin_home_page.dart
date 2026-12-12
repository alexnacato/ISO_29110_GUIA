import 'package:flutter/material.dart';

import '../session/session_client.dart';
import 'catalog_admin_page.dart';
import 'user_admin_page.dart';

class AdminHomePage extends StatelessWidget {
  const AdminHomePage({required this.session, super.key});
  final SessionData session;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Administración')),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListView(
          padding: const EdgeInsets.all(24),
          shrinkWrap: true,
          children: [
            Text(
              'Herramientas de gestión',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            const Text(
              'Los cambios en listas crean versiones nuevas para conservar las evaluaciones previas.',
            ),
            const SizedBox(height: 20),
            _AdminTile(
              icon: Icons.library_books_outlined,
              title: 'Normas, apartados e ítems',
              subtitle: 'Crear versiones, añadir apartados y editar listas de verificación.',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => CatalogAdminPage(session: session),
                ),
              ),
            ),
            const SizedBox(height: 12),
            _AdminTile(
              icon: Icons.manage_accounts_outlined,
              title: 'Cuentas y roles',
              subtitle: 'Crear, editar y desactivar cuentas de acceso.',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => UserAdminPage(session: session),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _AdminTile extends StatelessWidget {
  const _AdminTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      leading: Icon(icon, size: 30),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    ),
  );
}
