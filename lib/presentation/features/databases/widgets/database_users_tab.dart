import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../data/dto/database/database_instance_dto.dart';
import '../../../../data/dto/database/database_pg_user_dto.dart';
import '../../../../data/repositories_impl/database_repository_impl.dart';
import '../../../common/components/app_text_field.dart';
import '../../../common/components/simple_form_page.dart';
import '../../../common/components/app_toast.dart';
import '../../../common/components/bottom_sheet_surface.dart';
import '../../../common/components/split_list_group.dart';
import '../../../common/states/error_toast.dart';

class DatabaseUsersTab extends ConsumerStatefulWidget {
  const DatabaseUsersTab({
    super.key,
    required this.item,
    required this.type,
    required this.instance,
  });

  final DatabaseSearchItemDto item;
  final String type;
  final String instance;

  @override
  ConsumerState<DatabaseUsersTab> createState() => _DatabaseUsersTabState();
}

class _DatabaseUsersTabState extends ConsumerState<DatabaseUsersTab> {
  List<Map<String, dynamic>> _users = const [];
  List<Map<String, dynamic>> _grants = const [];
  List<DatabasePgUserDto> _pgUsers = const [];
  String _mongoPermission = '';
  bool _loading = true;

  bool get _isMysql => widget.type == 'mysql' || widget.type == 'mariadb';
  bool get _isPg => widget.type.startsWith('postgresql');
  bool get _isMongo => widget.type == 'mongodb';

  @override
  void initState() {
    super.initState();
    unawaited(_reload());
  }

  Future<void> _reload() async {
    setState(() => _loading = true);
    try {
      final repository = await ref.read(databaseRepositoryProvider.future);
      var users = const <Map<String, dynamic>>[];
      var grants = const <Map<String, dynamic>>[];
      var pgUsers = const <DatabasePgUserDto>[];
      var permission = '';
      if (_isMysql) {
        users = await repository.searchUsers(database: widget.instance);
        grants = await repository.searchGrants(database: widget.instance);
      } else if (_isPg) {
        pgUsers = await repository.searchPgUsers(database: widget.instance);
      } else if (_isMongo && widget.item.username.isNotEmpty) {
        permission = await repository.loadMongoPrivileges(
          database: widget.instance,
          name: widget.item.name,
          username: widget.item.username,
        );
      }
      if (!mounted) return;
      setState(() {
        _users = users;
        _grants = grants;
        _pgUsers = pgUsers;
        _mongoPermission = permission;
      });
    } catch (error) {
      if (!mounted) return;
      showErrorToast(context, error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _permissionLabel(AppLocalizations l10n, String value) {
    return switch (value) {
      'read' => l10n.databases_permissionRead,
      'readWrite' => l10n.databases_permissionReadWrite,
      'dbOwner' => l10n.databases_permissionDbOwner,
      'userAdmin' => l10n.databases_permissionUserAdmin,
      _ => value,
    };
  }

  List<String> _grantedDbs(String username, String host) {
    return _grants
        .where(
          (item) =>
              '${item['username']}' == username && '${item['host']}' == host,
        )
        .map((item) => '${item['db'] ?? item['database'] ?? ''}')
        .where((db) => db.isNotEmpty)
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    return ListView(
      padding: EdgeInsets.all(context.pagePadding),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.databases_usersGrants,
                style: AppTextStyles.titleM,
              ),
            ),
            if (_isMysql)
              TextButton.icon(
                onPressed: _showGrantSummary,
                icon: const Icon(TablerIcons.shield_check),
                label: Text(l10n.databases_grantsSummary),
              ),
            if (_isMysql)
              TextButton.icon(
                onPressed: _addMysqlUser,
                icon: const Icon(TablerIcons.plus, size: AppTokens.iconList),
                label: Text(l10n.databases_addUser),
              )
            else if (_isPg)
              TextButton.icon(
                onPressed: _addPgUser,
                icon: const Icon(TablerIcons.plus, size: AppTokens.iconList),
                label: Text(l10n.databases_addUser),
              )
            else
              TextButton.icon(
                onPressed: _bindUser,
                icon: const Icon(TablerIcons.link, size: AppTokens.iconList),
                label: Text(l10n.databases_bindUser),
              ),
          ],
        ),
        const SizedBox(height: AppTokens.s12),
        if (_isMysql)
          _mysqlList(l10n)
        else if (_isPg)
          _pgList(l10n)
        else
          _singleUser(l10n),
      ],
    );
  }

  Widget _mysqlList(AppLocalizations l10n) {
    if (_users.isEmpty) {
      return _empty(l10n);
    }
    return SplitListGroup(
      children: [
        for (final user in _users)
          _mysqlUserTile(
            l10n,
            username: '${user['username'] ?? ''}',
            host: '${user['host'] ?? '%'}',
            description: '${user['description'] ?? ''}',
          ),
      ],
    );
  }

  Widget _pgList(AppLocalizations l10n) {
    if (_pgUsers.isEmpty) {
      return _empty(l10n);
    }
    return SplitListGroup(
      children: [
        for (final user in _pgUsers) _pgUserTile(l10n, user),
      ],
    );
  }

  Widget _pgUserTile(AppLocalizations l10n, DatabasePgUserDto user) {
    final subtitle = [
      user.superUser ? l10n.databases_superUser : l10n.databases_normalUser,
      if (user.databases.isNotEmpty) user.databases.join(', '),
      if (user.description.isNotEmpty) user.description,
    ].join(' · ');
    return SplitListTile(
      leading: const Icon(TablerIcons.user),
      title: user.username,
      subtitle: subtitle,
      trailing: IconButton(
        tooltip: l10n.action_more,
        icon: const Icon(TablerIcons.dots_vertical),
        onPressed: () async {
          final value = await showSelectionMenu<String>(
            context,
            options: [
              SelectionOption(
                label: l10n.databases_editUser,
                value: 'edit',
                icon: TablerIcons.edit,
              ),
              SelectionOption(
                label: l10n.databases_changePassword,
                value: 'password',
                icon: TablerIcons.key,
              ),
              SelectionOption(
                label: l10n.databases_savePassword,
                value: 'save_password',
                icon: TablerIcons.database,
              ),
              SelectionOption(
                label: l10n.databases_grant,
                value: 'grant',
                icon: TablerIcons.shield_check,
              ),
              SelectionOption(
                label: l10n.databases_revoke,
                value: 'revoke',
                icon: TablerIcons.shield_off,
              ),
              SelectionOption(
                label: l10n.databases_deleteUser,
                value: 'delete',
                icon: TablerIcons.trash,
                danger: true,
              ),
            ],
          );
          if (value == null || !context.mounted) return;
          switch (value) {
            case 'edit':
              await _editPgUser(user);
            case 'password':
              await _changePgUserPassword(user.username);
            case 'save_password':
              await _savePgUserPassword(user.username);
            case 'grant':
              await _grantPg(user.username);
            case 'revoke':
              await _revokePg(user.username);
            case 'delete':
              await _deletePgUser(user.username);
          }
        },
      ),
    );
  }

  Widget _mysqlUserTile(
    AppLocalizations l10n, {
    required String username,
    required String host,
    required String description,
  }) {
    final granted = _grantedDbs(username, host);
    final subtitle = [
      '${l10n.databases_userHost}: $host',
      if (granted.isNotEmpty) granted.join(', '),
      if (description.isNotEmpty) description,
    ].join(' · ');
    return SplitListTile(
      leading: const Icon(TablerIcons.user),
      title: username,
      subtitle: subtitle,
      trailing: IconButton(
        tooltip: l10n.action_more,
        icon: const Icon(TablerIcons.dots_vertical),
        onPressed: () async {
          final value = await showSelectionMenu<String>(
            context,
            options: [
              SelectionOption(
                label: l10n.databases_editUser,
                value: 'edit',
                icon: TablerIcons.edit,
              ),
              SelectionOption(
                label: l10n.databases_changePassword,
                value: 'password',
                icon: TablerIcons.key,
              ),
              SelectionOption(
                label: l10n.databases_savePassword,
                value: 'save_password',
                icon: TablerIcons.database,
              ),
              SelectionOption(
                label: l10n.databases_grant,
                value: 'grant',
                icon: TablerIcons.shield_check,
              ),
              SelectionOption(
                label: l10n.databases_revoke,
                value: 'revoke',
                icon: TablerIcons.shield_off,
              ),
              SelectionOption(
                label: l10n.databases_deleteUser,
                value: 'delete',
                icon: TablerIcons.trash,
                danger: true,
              ),
            ],
          );
          if (value == null || !context.mounted) return;
          switch (value) {
            case 'edit':
              await _editUser(username, host, description);
            case 'password':
              await _changeUserPassword(username, host);
            case 'save_password':
              await _saveUserPassword(username, host);
            case 'grant':
              await _grant(username, host);
            case 'revoke':
              await _revoke(username, host);
            case 'delete':
              await _deleteUser(username, host);
          }
        },
      ),
    );
  }

  Widget _singleUser(AppLocalizations l10n) {
    final username = widget.item.username;
    if (username.isEmpty) {
      return _empty(l10n);
    }
    if (_isPg) {
      return SplitListGroup(
        children: [
          SplitListTile(
            leading: const Icon(TablerIcons.user),
            title: username,
            subtitle: widget.item.superUser == true
                ? l10n.databases_superUser
                : l10n.databases_normalUser,
            trailing: Switch(
              value: widget.item.superUser == true,
              onChanged: _togglePgSuperUser,
            ),
          ),
        ],
      );
    }
    return SplitListGroup(
      children: [
        SplitListTile(
          leading: const Icon(TablerIcons.user),
          title: username,
          subtitle: _mongoPermission.isEmpty
              ? l10n.databases_noUsers
              : _permissionLabel(l10n, _mongoPermission),
          trailing: IconButton(
            tooltip: l10n.action_more,
            icon: const Icon(TablerIcons.dots_vertical),
            onPressed: () async {
              final value = await showSelectionMenu<String>(
                context,
                options: [
                  for (final permission in const [
                    'read',
                    'readWrite',
                    'dbOwner',
                    'userAdmin',
                  ])
                    SelectionOption(
                      label: _permissionLabel(l10n, permission),
                      value: permission,
                    ),
                ],
              );
              if (value == null || !context.mounted) return;
              await _changeMongoPermission(value);
            },
          ),
        ),
      ],
    );
  }

  Widget _empty(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTokens.s32),
      child: Center(
        child: Text(
          l10n.databases_noUsers,
          style: AppTextStyles.bodyM.copyWith(
            color: context.scheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  Future<void> _addMysqlUser() async {
    final l10n = AppLocalizations.of(context);
    final username = TextEditingController();
    final host = TextEditingController(text: '%');
    final password = TextEditingController();
    final description = TextEditingController();
    final confirmed = await pushFormPage<bool>(
      context,
      Builder(
        builder: (pageContext) => SimpleFormPage(
          title: l10n.databases_addUser,
          onSave: () async => Navigator.of(pageContext).pop(true),
          children: [
            AppTextField(
              controller: username,
              label: l10n.databases_username,
              autofocus: true,
            ),
            const SizedBox(height: AppTokens.s12),
            AppTextField(controller: host, label: l10n.databases_host),
            const SizedBox(height: AppTokens.s12),
            AppTextField(
              controller: password,
              label: l10n.databases_password,
              obscure: true,
            ),
            const SizedBox(height: AppTokens.s12),
            AppTextField(
              controller: description,
              label: l10n.databases_description,
            ),
          ],
        ),
      ),
    );
    final name = username.text.trim();
    final hostValue = host.text.trim();
    final pass = password.text;
    final desc = description.text.trim();
    username.dispose();
    host.dispose();
    password.dispose();
    description.dispose();
    if (confirmed != true || name.isEmpty || pass.isEmpty) return;
    try {
      final repository = await ref.read(databaseRepositoryProvider.future);
      await repository.createUser(
        database: widget.instance,
        username: name,
        host: hostValue.isEmpty ? '%' : hostValue,
        password: pass,
        dbs: [widget.item.name],
        description: desc,
      );
      if (!mounted) return;
      AppToast.success(context, l10n.databases_userCreated);
      unawaited(_reload());
    } catch (error) {
      if (!mounted) return;
      showErrorToast(context, error);
    }
  }

  Future<void> _bindUser() async {
    final l10n = AppLocalizations.of(context);
    final username = TextEditingController();
    final password = TextEditingController();
    var superUser = false;
    final confirmed = await pushFormPage<bool>(
      context,
      StatefulBuilder(
        builder: (pageContext, setSheetState) => SimpleFormPage(
          title: l10n.databases_bindUser,
          onSave: () async => Navigator.of(pageContext).pop(true),
          children: [
            AppTextField(
              controller: username,
              label: l10n.databases_username,
              autofocus: true,
            ),
            const SizedBox(height: AppTokens.s12),
            AppTextField(
              controller: password,
              label: l10n.databases_password,
              obscure: true,
            ),
            if (_isPg)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.databases_superUser),
                value: superUser,
                onChanged: (value) => setSheetState(() => superUser = value),
              ),
          ],
        ),
      ),
    );
    final name = username.text.trim();
    final pass = password.text;
    username.dispose();
    password.dispose();
    if (confirmed != true || name.isEmpty || pass.isEmpty) return;
    try {
      final repository = await ref.read(databaseRepositoryProvider.future);
      if (_isPg) {
        await repository.bindPgUser(
          database: widget.instance,
          name: widget.item.name,
          username: name,
          password: pass,
          superUser: superUser,
        );
      } else {
        await repository.bindMongoUser(
          database: widget.instance,
          name: widget.item.name,
          username: name,
          password: pass,
        );
      }
      if (!mounted) return;
      AppToast.success(context, l10n.action_done);
      unawaited(_reload());
    } catch (error) {
      if (!mounted) return;
      showErrorToast(context, error);
    }
  }

  Future<void> _editUser(
    String username,
    String host,
    String description,
  ) async {
    final l10n = AppLocalizations.of(context);
    final newHost = TextEditingController(text: host);
    final note = TextEditingController(text: description);
    final confirmed = await pushFormPage<bool>(
      context,
      Builder(
        builder: (pageContext) => SimpleFormPage(
          title: l10n.databases_editUser,
          onSave: () async => Navigator.of(pageContext).pop(true),
          children: [
            AppTextField(
              controller: newHost,
              label: l10n.databases_host,
              autofocus: true,
            ),
            const SizedBox(height: AppTokens.s12),
            AppTextField(controller: note, label: l10n.databases_description),
          ],
        ),
      ),
    );
    final hostValue = newHost.text.trim();
    final noteValue = note.text.trim();
    newHost.dispose();
    note.dispose();
    if (confirmed != true || hostValue.isEmpty || !mounted) return;
    try {
      final repository = await ref.read(databaseRepositoryProvider.future);
      await repository.updateUser(
        database: widget.instance,
        username: username,
        host: host,
        newHost: hostValue,
        description: noteValue,
      );
      if (!mounted) return;
      AppToast.success(context, l10n.action_done);
      unawaited(_reload());
    } catch (error) {
      if (!mounted) return;
      showErrorToast(context, error);
    }
  }

  Future<void> _saveUserPassword(String username, String host) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController();
    final confirmed = await pushFormPage<bool>(
      context,
      Builder(
        builder: (pageContext) => SimpleFormPage(
          title: l10n.databases_savePassword,
          onSave: () async => Navigator.of(pageContext).pop(true),
          children: [
            AppTextField(
              controller: controller,
              label: l10n.databases_password,
              obscure: true,
              autofocus: true,
            ),
          ],
        ),
      ),
    );
    final value = controller.text;
    controller.dispose();
    if (confirmed != true || value.isEmpty || !mounted) return;
    try {
      final repository = await ref.read(databaseRepositoryProvider.future);
      await repository.saveUserPassword(
        database: widget.instance,
        username: username,
        host: host,
        password: value,
      );
      if (!mounted) return;
      AppToast.success(context, l10n.action_done);
    } catch (error) {
      if (!mounted) return;
      showErrorToast(context, error);
    }
  }

  Future<void> _showGrantSummary() async {
    final l10n = AppLocalizations.of(context);
    try {
      final repository = await ref.read(databaseRepositoryProvider.future);
      final summary = await repository.getGrantsSummary(
        database: widget.instance,
        dbs: [widget.item.name],
      );
      if (!mounted) return;
      await showAppSheet<void>(
        context: context,
        builder: (sheetContext) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.databases_grantsSummary, style: AppTextStyles.titleL),
            const SizedBox(height: AppTokens.s12),
            if (summary.isEmpty)
              Text(
                l10n.databases_noUsers,
                style: AppTextStyles.bodyS.copyWith(
                  color: sheetContext.scheme.onSurfaceVariant,
                ),
              )
            else
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final entry in summary.entries)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(entry.key),
                        subtitle: Text(
                          entry.value is List
                              ? (entry.value as List)
                                    .whereType<Map>()
                                    .map(
                                      (item) =>
                                          '${item['username'] ?? item['user'] ?? item['name'] ?? ''}',
                                    )
                                    .where((value) => value.isNotEmpty)
                                    .join(' · ')
                              : '${entry.value}',
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      );
    } catch (error) {
      if (!mounted) return;
      showErrorToast(context, error);
    }
  }

  Future<void> _changeUserPassword(String username, String host) async {
    final l10n = AppLocalizations.of(context);
    try {
      final repository = await ref.read(databaseRepositoryProvider.future);
      final apps = await repository.checkMysqlUserPasswordApps(
        database: widget.instance,
        username: username,
        host: host,
        newHost: host,
      );
      if (!mounted) return;
      if (apps.isNotEmpty) {
        final proceed = await showConfirmSheet(
          context,
          title: l10n.databases_changePassword,
          message: l10n.databases_passwordInUse(apps.join(', ')),
          confirmLabel: l10n.action_confirm,
        );
        if (!proceed || !mounted) return;
      }
    } catch (_) {
      // The check is advisory; older panels may not support it.
    }
    if (!mounted) return;
    final controller = TextEditingController();
    final confirmed = await pushFormPage<bool>(
      context,
      Builder(
        builder: (pageContext) => SimpleFormPage(
          title: l10n.databases_changePassword,
          onSave: () async => Navigator.of(pageContext).pop(true),
          children: [
            AppTextField(
              controller: controller,
              label: l10n.databases_newPassword,
              obscure: true,
              autofocus: true,
            ),
          ],
        ),
      ),
    );
    final value = controller.text;
    controller.dispose();
    if (confirmed != true || value.isEmpty) return;
    try {
      final repository = await ref.read(databaseRepositoryProvider.future);
      await repository.changeUserPassword(
        database: widget.instance,
        username: username,
        host: host,
        password: value,
      );
      if (!mounted) return;
      AppToast.success(context, l10n.databases_passwordChanged);
    } catch (error) {
      if (!mounted) return;
      showErrorToast(context, error);
    }
  }

  Future<void> _grant(String username, String host) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController(text: widget.item.name);
    final confirmed = await pushFormPage<bool>(
      context,
      Builder(
        builder: (pageContext) => SimpleFormPage(
          title: l10n.databases_grant,
          onSave: () async => Navigator.of(pageContext).pop(true),
          children: [
            AppTextField(
              controller: controller,
              label: l10n.databases_grantDatabase,
              autofocus: true,
            ),
          ],
        ),
      ),
    );
    final db = controller.text.trim();
    controller.dispose();
    if (confirmed != true || db.isEmpty) return;
    try {
      final repository = await ref.read(databaseRepositoryProvider.future);
      await repository.grantUser(
        database: widget.instance,
        db: db,
        username: username,
        host: host,
      );
      if (!mounted) return;
      AppToast.success(context, l10n.action_done);
      unawaited(_reload());
    } catch (error) {
      if (!mounted) return;
      showErrorToast(context, error);
    }
  }

  Future<void> _revoke(String username, String host) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController(text: widget.item.name);
    final confirmed = await pushFormPage<bool>(
      context,
      Builder(
        builder: (pageContext) => SimpleFormPage(
          title: l10n.databases_revoke,
          onSave: () async => Navigator.of(pageContext).pop(true),
          children: [
            AppTextField(
              controller: controller,
              label: l10n.databases_grantDatabase,
              autofocus: true,
            ),
          ],
        ),
      ),
    );
    final db = controller.text.trim();
    controller.dispose();
    if (confirmed != true || db.isEmpty) return;
    try {
      final repository = await ref.read(databaseRepositoryProvider.future);
      await repository.revokeGrant(
        database: widget.instance,
        db: db,
        username: username,
        host: host,
      );
      if (!mounted) return;
      AppToast.success(context, l10n.action_done);
      unawaited(_reload());
    } catch (error) {
      if (!mounted) return;
      showErrorToast(context, error);
    }
  }

  Future<void> _deleteUser(String username, String host) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmSheet(
      context,
      title: l10n.databases_deleteUser,
      message: '$username@$host',
      confirmLabel: l10n.action_delete,
      requireText: username,
    );
    if (!confirmed) return;
    try {
      final repository = await ref.read(databaseRepositoryProvider.future);
      await repository.deleteUser(
        database: widget.instance,
        username: username,
        host: host,
      );
      if (!mounted) return;
      AppToast.success(context, l10n.action_done);
      unawaited(_reload());
    } catch (error) {
      if (!mounted) return;
      showErrorToast(context, error);
    }
  }

  Future<void> _togglePgSuperUser(bool value) async {
    final l10n = AppLocalizations.of(context);
    try {
      final repository = await ref.read(databaseRepositoryProvider.future);
      await repository.changePgPrivileges(
        database: widget.instance,
        name: widget.item.name,
        username: widget.item.username,
        superUser: value,
      );
      if (!mounted) return;
      AppToast.success(context, l10n.databases_permissionUpdated);
      unawaited(_reload());
    } catch (error) {
      if (!mounted) return;
      showErrorToast(context, error);
    }
  }

  Future<void> _addPgUser() async {
    final l10n = AppLocalizations.of(context);
    final username = TextEditingController();
    final password = TextEditingController();
    final description = TextEditingController();
    var superUser = false;
    final confirmed = await pushFormPage<bool>(
      context,
      StatefulBuilder(
        builder: (pageContext, setSheetState) => SimpleFormPage(
          title: l10n.databases_addUser,
          onSave: () async => Navigator.of(pageContext).pop(true),
          children: [
            AppTextField(
              controller: username,
              label: l10n.databases_username,
              autofocus: true,
            ),
            const SizedBox(height: AppTokens.s12),
            AppTextField(
              controller: password,
              label: l10n.databases_password,
              obscure: true,
            ),
            const SizedBox(height: AppTokens.s12),
            AppTextField(
              controller: description,
              label: l10n.databases_description,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.databases_superUser),
              value: superUser,
              onChanged: (value) => setSheetState(() => superUser = value),
            ),
          ],
        ),
      ),
    );
    final name = username.text.trim();
    final pass = password.text;
    final note = description.text.trim();
    username.dispose();
    password.dispose();
    description.dispose();
    if (confirmed != true || name.isEmpty || pass.isEmpty || !mounted) return;
    try {
      final repository = await ref.read(databaseRepositoryProvider.future);
      await repository.createPgUser(
        database: widget.instance,
        username: name,
        password: pass,
        description: note,
        superUser: superUser,
      );
      if (!mounted) return;
      AppToast.success(context, l10n.databases_userCreated);
      unawaited(_reload());
    } catch (error) {
      if (!mounted) return;
      showErrorToast(context, error);
    }
  }

  Future<void> _editPgUser(DatabasePgUserDto user) async {
    final l10n = AppLocalizations.of(context);
    final description = TextEditingController(text: user.description);
    var superUser = user.superUser;
    final confirmed = await pushFormPage<bool>(
      context,
      StatefulBuilder(
        builder: (pageContext, setSheetState) => SimpleFormPage(
          title: l10n.databases_editUser,
          onSave: () async => Navigator.of(pageContext).pop(true),
          children: [
            AppTextField(
              controller: description,
              label: l10n.databases_description,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.databases_superUser),
              value: superUser,
              onChanged: (value) => setSheetState(() => superUser = value),
            ),
          ],
        ),
      ),
    );
    final note = description.text.trim();
    description.dispose();
    if (confirmed != true || !mounted) return;
    try {
      final repository = await ref.read(databaseRepositoryProvider.future);
      await repository.updatePgUser(
        database: widget.instance,
        username: user.username,
        description: note,
        superUser: superUser,
      );
      if (!mounted) return;
      AppToast.success(context, l10n.action_done);
      unawaited(_reload());
    } catch (error) {
      if (!mounted) return;
      showErrorToast(context, error);
    }
  }

  Future<void> _changePgUserPassword(String username) async {
    final l10n = AppLocalizations.of(context);
    try {
      final repository = await ref.read(databaseRepositoryProvider.future);
      final apps = await repository.checkPgUserPasswordApps(
        database: widget.instance,
        username: username,
      );
      if (!mounted) return;
      if (apps.isNotEmpty) {
        final proceed = await showConfirmSheet(
          context,
          title: l10n.databases_changePassword,
          message: l10n.databases_passwordInUse(apps.join(', ')),
          confirmLabel: l10n.action_confirm,
        );
        if (!proceed || !mounted) return;
      }
      final controller = TextEditingController();
      final confirmed = await pushFormPage<bool>(
        context,
        Builder(
          builder: (pageContext) => SimpleFormPage(
            title: l10n.databases_changePassword,
            onSave: () async => Navigator.of(pageContext).pop(true),
            children: [
              AppTextField(
                controller: controller,
                label: l10n.databases_newPassword,
                obscure: true,
                autofocus: true,
              ),
            ],
          ),
        ),
      );
      final value = controller.text;
      controller.dispose();
      if (confirmed != true || value.isEmpty || !mounted) return;
      await repository.changePgUserPassword(
        database: widget.instance,
        username: username,
        password: value,
      );
      if (!mounted) return;
      AppToast.success(context, l10n.databases_passwordChanged);
    } catch (error) {
      if (!mounted) return;
      showErrorToast(context, error);
    }
  }

  Future<void> _savePgUserPassword(String username) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController();
    final confirmed = await pushFormPage<bool>(
      context,
      Builder(
        builder: (pageContext) => SimpleFormPage(
          title: l10n.databases_savePassword,
          onSave: () async => Navigator.of(pageContext).pop(true),
          children: [
            AppTextField(
              controller: controller,
              label: l10n.databases_password,
              obscure: true,
              autofocus: true,
            ),
          ],
        ),
      ),
    );
    final value = controller.text;
    controller.dispose();
    if (confirmed != true || value.isEmpty || !mounted) return;
    try {
      final repository = await ref.read(databaseRepositoryProvider.future);
      await repository.savePgUserPassword(
        database: widget.instance,
        username: username,
        password: value,
      );
      if (!mounted) return;
      AppToast.success(context, l10n.action_done);
    } catch (error) {
      if (!mounted) return;
      showErrorToast(context, error);
    }
  }

  Future<void> _grantPg(String username) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController(text: widget.item.name);
    final confirmed = await pushFormPage<bool>(
      context,
      Builder(
        builder: (pageContext) => SimpleFormPage(
          title: l10n.databases_grant,
          onSave: () async => Navigator.of(pageContext).pop(true),
          children: [
            AppTextField(
              controller: controller,
              label: l10n.databases_grantDatabase,
              autofocus: true,
            ),
          ],
        ),
      ),
    );
    final db = controller.text.trim();
    controller.dispose();
    if (confirmed != true || db.isEmpty || !mounted) return;
    try {
      final repository = await ref.read(databaseRepositoryProvider.future);
      await repository.grantPgDatabase(
        database: widget.instance,
        name: db,
        username: username,
      );
      if (!mounted) return;
      AppToast.success(context, l10n.action_done);
      unawaited(_reload());
    } catch (error) {
      if (!mounted) return;
      showErrorToast(context, error);
    }
  }

  Future<void> _revokePg(String username) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController(text: widget.item.name);
    final confirmed = await pushFormPage<bool>(
      context,
      Builder(
        builder: (pageContext) => SimpleFormPage(
          title: l10n.databases_revoke,
          onSave: () async => Navigator.of(pageContext).pop(true),
          children: [
            AppTextField(
              controller: controller,
              label: l10n.databases_grantDatabase,
              autofocus: true,
            ),
          ],
        ),
      ),
    );
    final db = controller.text.trim();
    controller.dispose();
    if (confirmed != true || db.isEmpty || !mounted) return;
    try {
      final repository = await ref.read(databaseRepositoryProvider.future);
      await repository.revokePgDatabase(
        database: widget.instance,
        name: db,
        username: username,
      );
      if (!mounted) return;
      AppToast.success(context, l10n.action_done);
      unawaited(_reload());
    } catch (error) {
      if (!mounted) return;
      showErrorToast(context, error);
    }
  }

  Future<void> _deletePgUser(String username) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmSheet(
      context,
      title: l10n.databases_deleteUser,
      message: username,
      confirmLabel: l10n.action_delete,
      requireText: username,
    );
    if (!confirmed || !mounted) return;
    try {
      final repository = await ref.read(databaseRepositoryProvider.future);
      await repository.deletePgUser(
        database: widget.instance,
        username: username,
      );
      if (!mounted) return;
      AppToast.success(context, l10n.action_done);
      unawaited(_reload());
    } catch (error) {
      if (!mounted) return;
      showErrorToast(context, error);
    }
  }

  Future<void> _changeMongoPermission(String permission) async {
    final l10n = AppLocalizations.of(context);
    try {
      final repository = await ref.read(databaseRepositoryProvider.future);
      await repository.changeMongoPrivileges(
        database: widget.instance,
        name: widget.item.name,
        username: widget.item.username,
        permission: permission,
      );
      if (!mounted) return;
      AppToast.success(context, l10n.databases_permissionUpdated);
      unawaited(_reload());
    } catch (error) {
      if (!mounted) return;
      showErrorToast(context, error);
    }
  }
}
