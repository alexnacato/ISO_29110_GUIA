import 'dart:typed_data';

import 'package:sqlite3/sqlite3.dart';

import 'auth_store.dart';

const basicProfileCode = '29110-5-1-2';

enum ProjectRole {
  GP,
  LT,
  AN,
  DIS,
  PR,
  ET,
  CL;

  static Set<ProjectRole> parseResponsibility(String value) {
    final codes = RegExp(r'[A-Z]+').allMatches(value.toUpperCase());
    return {
      for (final match in codes)
        for (final role in values)
          if (match[0] == role.name) role,
    };
  }
}

class ProjectTeam {
  ProjectTeam(this._db) {
    _db.execute('''
      CREATE TABLE IF NOT EXISTS managed_project_teams (
        organization_id INTEGER PRIMARY KEY REFERENCES organizations(id)
      )
    ''');
    _db.execute('''
      CREATE TABLE IF NOT EXISTS project_team_roles (
        organization_id INTEGER NOT NULL REFERENCES managed_project_teams(organization_id),
        user_id INTEGER NOT NULL REFERENCES users(id),
        role TEXT NOT NULL CHECK (role IN ('GP','LT','AN','DIS','PR','ET','CL')),
        PRIMARY KEY (organization_id, user_id, role)
      )
    ''');
    _db.execute('''
      CREATE TABLE IF NOT EXISTS organization_work_statements (
        organization_id INTEGER PRIMARY KEY REFERENCES organizations(id),
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        submitted_by TEXT NOT NULL,
        submitted_at TEXT NOT NULL,
        document BLOB
      )
    ''');
  }

  final Database _db;

  bool isManaged(int organizationId) => _db.select(
    'SELECT 1 FROM managed_project_teams WHERE organization_id = ?',
    [organizationId],
  ).isNotEmpty;

  Map<int, Set<ProjectRole>> assignments(int organizationId, {int? userId}) {
    final rows = _db.select(
      'SELECT user_id, role FROM project_team_roles WHERE organization_id = ?'
      '${userId == null ? '' : ' AND user_id = ?'} ORDER BY user_id, role',
      [organizationId, if (userId != null) userId],
    );
    final roles = <int, Set<ProjectRole>>{};
    for (final row in rows) {
      (roles[row['user_id'] as int] ??= {}).add(
        ProjectRole.values.byName(row['role'] as String),
      );
    }
    return roles;
  }

  void setRoles(int organizationId, int userId, Set<ProjectRole> roles) {
    _db.execute('BEGIN IMMEDIATE');
    try {
      if (roles.isNotEmpty) {
        _db.execute('INSERT OR IGNORE INTO managed_project_teams VALUES (?)', [
          organizationId,
        ]);
      }
      _db.execute(
        'DELETE FROM project_team_roles WHERE organization_id = ? AND user_id = ?',
        [organizationId, userId],
      );
      for (final role in roles) {
        _db.execute('INSERT INTO project_team_roles VALUES (?, ?, ?)', [
          organizationId,
          userId,
          role.name,
        ]);
      }
      _db.execute('COMMIT');
    } catch (_) {
      _db.execute('ROLLBACK');
      rethrow;
    }
  }

  ProjectAccess access(UserAccount user, int organizationId) => ProjectAccess(
    user.role,
    isManaged(organizationId),
    assignments(organizationId, userId: user.id)[user.id] ?? const {},
  );

  Map<String, Object?>? statement(int organizationId) => _db
      .select(
        '''
    SELECT title, description, submitted_by AS submittedBy,
           submitted_at AS submittedAt, document IS NOT NULL AS hasDocument
    FROM organization_work_statements WHERE organization_id = ?
  ''',
        [organizationId],
      )
      .firstOrNull;

  Uint8List? statementDocument(int organizationId) =>
      _db.select(
            'SELECT document FROM organization_work_statements WHERE organization_id = ?',
            [organizationId],
          ).firstOrNull?['document']
          as Uint8List?;

  void saveStatement(
    int organizationId,
    String title,
    String description,
    String author,
    Uint8List? document,
  ) => _db.execute(
    '''
    INSERT INTO organization_work_statements VALUES (?, ?, ?, ?, ?, ?)
    ON CONFLICT (organization_id) DO UPDATE SET
      title = excluded.title, description = excluded.description,
      submitted_by = excluded.submitted_by, submitted_at = excluded.submitted_at,
      document = COALESCE(excluded.document, organization_work_statements.document)
  ''',
    [
      organizationId,
      title,
      description,
      author,
      DateTime.now().toUtc().toIso8601String(),
      document,
    ],
  );
}

class ProjectAccess {
  const ProjectAccess(this.accountRole, this.managed, this.roles);

  final UserRole accountRole;
  final bool managed;
  final Set<ProjectRole> roles;

  bool get _admin => accountRole == UserRole.administrator;
  bool get _consultant => accountRole == UserRole.consultant;
  bool get canRead =>
      _admin ||
      !managed ||
      (_consultant
          ? roles.contains(ProjectRole.CL)
          : roles.any((role) => role != ProjectRole.CL));
  bool get publishedOnly => managed && _consultant;

  bool scopesDraft(String partCode, String status) =>
      managed &&
      !_consultant &&
      partCode == basicProfileCode &&
      status == 'in_progress' &&
      !canFinalize(partCode);
  bool get canSubmitStatement =>
      _admin ||
      (managed &&
          canRead &&
          (_consultant ||
              roles.contains(ProjectRole.GP) ||
              roles.contains(ProjectRole.LT)));
  bool get canWrite =>
      canRead &&
      !_consultant &&
      (_admin || !managed || roles.any((role) => role != ProjectRole.CL));

  bool canFinalize(String partCode) =>
      canWrite &&
      (_admin ||
          !managed ||
          partCode != basicProfileCode ||
          roles.contains(ProjectRole.GP) ||
          roles.contains(ProjectRole.LT));

  bool canAnswer(String partCode, String responsibleRole) =>
      canWrite &&
      (partCode != basicProfileCode ||
          contributorRoles(responsibleRole).isNotEmpty);

  List<ProjectRole> contributorRoles(String responsibility) =>
      ProjectRole.parseResponsibility(responsibility)
          .where(
            (role) =>
                role != ProjectRole.CL &&
                (_admin || !managed || roles.contains(role)),
          )
          .toList();
}
