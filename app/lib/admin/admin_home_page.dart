import 'package:flutter/material.dart';

import '../design/app_theme.dart';
import '../design/ui.dart';
import '../session/session_client.dart';
import 'catalog_admin_page.dart';
import 'user_admin_page.dart';
import 'project_team_page.dart';
import 'library_admin_page.dart';

class AdminHomePage extends StatelessWidget {
  const AdminHomePage({required this.session, super.key});
  final SessionData session;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: techAppBar(
      context,
      title: 'Administración',
      kicker: 'Gestión del sistema',
    ),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 880),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFEAF5EE), Color(0xFFFDFBF4)],
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppTheme.hairline),
                boxShadow: AppTheme.softShadow,
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  Positioned(
                    right: -50,
                    top: -70,
                    child: Container(
                      width: 180,
                      height: 180,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.gold.withValues(alpha: .16),
                      ),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.all(26),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        MonoLabel(
                          'Consola administrativa',
                          color: AppTheme.green,
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Herramientas de gestión',
                          style: TextStyle(
                            color: AppTheme.ink,
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            height: 1.05,
                            letterSpacing: -0.9,
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Los cambios en listas crean versiones nuevas para conservar '
                          'las evaluaciones previas.',
                          style: TextStyle(
                            color: AppTheme.body,
                            fontSize: 13,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            _AdminTile(
              index: '01',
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
              index: '02',
              icon: Icons.manage_accounts_outlined,
              title: 'Cuentas y roles',
              subtitle: 'Crear, editar y desactivar cuentas de acceso.',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => UserAdminPage(session: session),
                ),
              ),
            ),
            const SizedBox(height: 12),
            _AdminTile(
              index: '03',
              icon: Icons.groups_outlined,
              title: 'Roles del Perfil Básico',
              subtitle:
                  'Asignar roles del equipo y del cliente por organización.',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ProjectTeamPage(session: session),
                ),
              ),
            ),
            const SizedBox(height: 12),
            _AdminTile(
              index: '04',
              icon: Icons.folder_copy_outlined,
              title: 'Familias y fichas públicas',
              subtitle: 'Gestionar las fichas que aparecen en la biblioteca y el mapa.',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => LibraryAdminPage(session: session),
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
    required this.index,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String index;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: AppTheme.hairline),
        ),
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppTheme.greenSoft,
                borderRadius: BorderRadius.circular(3),
                border: Border.all(color: AppTheme.green.withValues(alpha: .3)),
              ),
              child: Icon(icon, color: AppTheme.greenDark, size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MonoLabel(index, color: AppTheme.green, size: 9),
                  const SizedBox(height: 4),
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 3),
                  Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            const SizedBox(width: 12),
            const Icon(Icons.arrow_forward, size: 18, color: AppTheme.green),
          ],
        ),
      ),
    ),
  );
}
