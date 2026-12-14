import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../design/ui.dart';
import '../evaluation/basic_profile_roles.dart';
import '../evaluation/evaluation_client.dart';
import '../session/session_client.dart';

class ProjectTeamPage extends StatefulWidget {
  const ProjectTeamPage({required this.session, super.key});

  final SessionData session;

  @override
  State<ProjectTeamPage> createState() => _ProjectTeamPageState();
}

class _ProjectTeamPageState extends State<ProjectTeamPage> {
  final client = http.Client();
  List<OrganizationRecord> organizations = [];
  List<Map<String, dynamic>> users = [];
  Map<String, dynamic> assignments = {};
  int? organizationId;
  int? userId;
  Set<String> roles = {};
  bool managed = false;
  bool busy = true;
  bool teamLoaded = false;
  String? notice;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    client.close();
    super.dispose();
  }

  Future<Map<String, dynamic>> _read(String path) async {
    final response = await client.get(Uri.base.resolve(path));
    if (response.statusCode != 200) throw StateError('Acceso no disponible');
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<void> _load() async {
    setState(() {
      busy = true;
      notice = null;
    });
    try {
      final data = await Future.wait([
        _read('/api/organizations'),
        _read('/api/users'),
      ]);
      if (!mounted) return;
      setState(() {
        organizations = (data[0]['organizations'] as List)
            .cast<Map<String, dynamic>>()
            .map(OrganizationRecord.fromJson)
            .toList();
        users = (data[1]['users'] as List).cast<Map<String, dynamic>>();
        busy = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        busy = false;
        notice = 'No se pudieron cargar las organizaciones y cuentas.';
      });
    }
  }

  Future<void> _selectOrganization(int id) async {
    setState(() {
      organizationId = id;
      userId = null;
      busy = true;
      teamLoaded = false;
      notice = null;
    });
    try {
      final data = await _read('/api/organizations/$id/team');
      if (!mounted) return;
      setState(() {
        _applyTeam(data);
        teamLoaded = true;
        busy = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        busy = false;
        notice = 'No se pudo cargar el equipo de la organización.';
      });
    }
  }

  void _applyTeam(Map<String, dynamic> data) {
    managed = data['managed'] as bool;
    assignments = data['assignments'] as Map<String, dynamic>;
  }

  Future<void> _save() async {
    setState(() {
      busy = true;
      notice = null;
    });
    try {
      final response = await client.put(
        Uri.base.resolve('/api/organizations/$organizationId/team/$userId'),
        headers: {
          'content-type': 'application/json',
          'x-csrf-token': widget.session.csrfToken,
        },
        body: jsonEncode({'roles': roles.toList()}),
      );
      if (!mounted) return;
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      setState(() {
        if (response.statusCode == 200) _applyTeam(data);
        notice = response.statusCode == 200
            ? 'Asignación guardada.'
            : data['error'] as String? ?? 'No se pudo guardar la asignación.';
        busy = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        busy = false;
        notice = 'No se pudo guardar la asignación.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = users.where((user) => user['id'] == userId).firstOrNull;
    final allowed = user == null || user['active'] != true
        ? const <String>[]
        : user['role'] == 'consultant'
        ? ['CL']
        : basicProfileRoles.keys.where((code) => code != 'CL').toList();
    final savedRoles =
        (assignments['$userId'] as List?)?.cast<String>().toSet() ?? <String>{};
    return Scaffold(
      appBar: techAppBar(context, title: 'Roles del Perfil Básico'),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              SurfacePanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DropdownButtonFormField<int>(
                      isExpanded: true,
                      initialValue: organizationId,
                      decoration: const InputDecoration(
                        labelText: 'Organización',
                      ),
                      items: [
                        for (final org in organizations)
                          DropdownMenuItem(
                            value: org.id,
                            child: Text(
                              org.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: busy
                          ? null
                          : (id) {
                              if (id != null) _selectOrganization(id);
                            },
                    ),
                    if (teamLoaded) ...[
                      const SizedBox(height: 12),
                      Text(
                        managed
                            ? 'Acceso por equipo activo. Los clientes asignados pueden consultar evaluaciones finalizadas.'
                            : 'Al guardar la primera asignación, el acceso a esta organización quedará limitado al equipo asignado y a los administradores.',
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<int>(
                        key: ValueKey(organizationId),
                        isExpanded: true,
                        initialValue: userId,
                        decoration: const InputDecoration(labelText: 'Cuenta'),
                        items: [
                          for (final account in users)
                            DropdownMenuItem(
                              value: account['id'] as int,
                              child: Text(
                                '${account['displayName']} · ${account['username']}'
                                '${account['active'] == true ? '' : ' (inactiva)'}',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: busy
                            ? null
                            : (id) => setState(() {
                                userId = id;
                                roles =
                                    (assignments['$id'] as List?)
                                        ?.cast<String>()
                                        .toSet() ??
                                    {};
                                notice = null;
                              }),
                      ),
                    ],
                    if (user != null && teamLoaded) ...[
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final role in basicProfileRoles.entries)
                            if (allowed.contains(role.key) ||
                                roles.contains(role.key))
                              FilterChip(
                                label: Text('${role.key} · ${role.value}'),
                                selected: roles.contains(role.key),
                                onSelected: busy
                                    ? null
                                    : (selected) => setState(() {
                                        if (selected &&
                                            allowed.contains(role.key)) {
                                          roles.add(role.key);
                                        } else {
                                          roles.remove(role.key);
                                        }
                                      }),
                              ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed:
                            busy ||
                                !roles.every(allowed.contains) ||
                                (roles.length == savedRoles.length &&
                                    roles.containsAll(savedRoles))
                            ? null
                            : _save,
                        child: const Text('Guardar roles'),
                      ),
                    ],
                    if (!busy && !teamLoaded && organizations.isEmpty)
                      TextButton(
                        onPressed: _load,
                        child: const Text('Recargar organizaciones'),
                      ),
                    if (!busy && !teamLoaded && organizationId != null)
                      TextButton(
                        onPressed: () => _selectOrganization(organizationId!),
                        child: const Text('Reintentar'),
                      ),
                    if (busy)
                      const Padding(
                        padding: EdgeInsets.only(top: 16),
                        child: LinearProgressIndicator(),
                      ),
                    if (notice != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(notice!),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
