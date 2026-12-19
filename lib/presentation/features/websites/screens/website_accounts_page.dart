import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:go_router/go_router.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../data/dto/website/ssl_manage_dtos.dart';
import '../../../../data/dto/website/website_acme_account_dto.dart';
import '../../../../data/repositories_impl/website_repository_impl.dart';
import '../../../common/components/app_bar_large.dart';
import '../../../common/components/app_text_field.dart';
import '../../../common/components/simple_form_page.dart';
import '../../../common/components/app_toast.dart';
import '../../../common/components/bottom_sheet_surface.dart';
import '../../../common/components/buttons.dart';
import '../../../common/components/segmented_tabs.dart';
import '../../../common/components/skeleton.dart';
import '../../../common/components/split_list_group.dart';
import '../../../common/components/tonal_card.dart';
import '../../../common/states/async_state_view.dart';
import '../../../common/states/empty_state.dart';
import '../../../common/states/error_toast.dart';

final _acmeProvider = FutureProvider.autoDispose<List<WebsiteAcmeAccountDto>>((
  ref,
) async {
  final repository = await ref.watch(websiteRepositoryProvider.future);
  final page = await repository.searchAcmeAccountsPaged({
    'page': 1,
    'pageSize': 100,
  });
  return page.items;
}, name: 'websiteAcmeAccountsProvider');

final _dnsProvider = FutureProvider.autoDispose<List<DnsAccountDto>>((
  ref,
) async {
  final repository = await ref.watch(websiteRepositoryProvider.future);
  final page = await repository.searchDnsAccounts({'page': 1, 'pageSize': 100});
  return page.items;
}, name: 'websiteDnsAccountsProvider');

final _caProvider = FutureProvider.autoDispose<List<CaDto>>((ref) async {
  final repository = await ref.watch(websiteRepositoryProvider.future);
  final page = await repository.searchCaAccounts({'page': 1, 'pageSize': 100});
  return page.items;
}, name: 'websiteCaAccountsProvider');

class WebsiteAccountsPage extends ConsumerWidget {
  const WebsiteAccountsPage({super.key, required this.serverId});

  final int serverId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBarLarge(
        title: l10n.websites_certificateAccounts,
        actions: [
          AppIconButton(
            icon: TablerIcons.refresh,
            tooltip: l10n.action_refresh,
            onPressed: () {
              ref.invalidate(_acmeProvider);
              ref.invalidate(_dnsProvider);
              ref.invalidate(_caProvider);
            },
          ),
        ],
      ),
      body: SegmentedTabsView(
        labels: const ['ACME', 'DNS', 'CA'],
        children: [const _AcmeTab(), _DnsTab(serverId: serverId), const _CaTab()],
      ),
    );
  }
}

/// Opens certificate accounts as a sheet above the website action sheet.
Future<void> showWebsiteAccountsSheet(BuildContext context, {int? serverId}) {
  final l10n = AppLocalizations.of(context);
  return showAppSheet<void>(
    context: context,
    maxHeightFactor: 0.92,
    builder: (sheetContext) => SizedBox(
      height: MediaQuery.sizeOf(sheetContext).height * 0.76,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.websites_certificateAccounts,
                  style: AppTextStyles.titleM,
                ),
              ),
              IconButton(
                tooltip: l10n.action_close,
                onPressed: () => Navigator.of(sheetContext).pop(),
                icon: const Icon(TablerIcons.x),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.s8),
          Expanded(
            child: SegmentedTabsView(
              labels: ['ACME', 'DNS', 'CA'],
              children: [const _AcmeTab(), _DnsTab(serverId: serverId ?? 0), const _CaTab()],
            ),
          ),
        ],
      ),
    ),
  );
}

class _AcmeTab extends ConsumerWidget {
  const _AcmeTab();

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final email = TextEditingController();
    final url = TextEditingController();
    final eabKid = TextEditingController();
    final eabHmacKey = TextEditingController();
    String type = 'letsencrypt';
    bool useEab = false;
    bool useProxy = false;
    final saved = await pushFormPage<bool>(
      context,
      StatefulBuilder(
        builder: (pageContext, setState) => SimpleFormPage(
          title: l10n.websites_addAcme,
          saveLabel: l10n.action_create,
          onSave: () async => Navigator.of(pageContext).pop(true),
          children: [
            AppTextField(controller: email, label: l10n.websites_email),
            const SizedBox(height: AppTokens.s12),
            DropdownButtonFormField<String>(
              initialValue: type,
              decoration: InputDecoration(labelText: l10n.websites_acmeType),
              items: [
                const DropdownMenuItem(
                  value: 'letsencrypt',
                  child: Text('Let\'s Encrypt'),
                ),
                const DropdownMenuItem(
                  value: 'zerossl',
                  child: Text('ZeroSSL'),
                ),
                DropdownMenuItem(
                  value: 'custom',
                  child: Text(l10n.common_custom),
                ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => type = value);
              },
            ),
            if (type == 'custom') ...[
              const SizedBox(height: AppTokens.s12),
              AppTextField(controller: url, label: l10n.websites_caDirUrl),
            ],
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.websites_useProxy),
              value: useProxy,
              onChanged: (value) => setState(() => useProxy = value),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.websites_useEab),
              value: useEab,
              onChanged: (value) => setState(() => useEab = value),
            ),
            if (useEab) ...[
              const SizedBox(height: AppTokens.s12),
              AppTextField(controller: eabKid, label: l10n.websites_eabKid),
              const SizedBox(height: AppTokens.s12),
              AppTextField(
                controller: eabHmacKey,
                label: l10n.websites_eabHmacKey,
                obscure: true,
              ),
            ],
          ],
        ),
      ),
    );
    final mail = email.text.trim();
    final caUrl = url.text.trim();
    final eabKidValue = eabKid.text.trim();
    final eabHmacKeyValue = eabHmacKey.text.trim();
    email.dispose();
    url.dispose();
    eabKid.dispose();
    eabHmacKey.dispose();
    if (saved != true || !context.mounted || mail.isEmpty) return;
    try {
      final repository = await ref.read(websiteRepositoryProvider.future);
      await repository.createAcmeAccount(
        AcmeAccountCreateReq(
          email: mail,
          type: type,
          keyType: 'EC256',
          caDirURL: type == 'custom' ? caUrl : '',
          eabKid: useEab ? eabKidValue : '',
          eabHmacKey: useEab ? eabHmacKeyValue : '',
          useProxy: useProxy,
          useEAB: useEab,
        ),
      );
      ref.invalidate(_acmeProvider);
      if (!context.mounted) return;
      AppToast.success(context, l10n.action_done);
    } catch (error) {
      if (!context.mounted) return;
      showErrorToast(context, error);
    }
  }

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref,
    WebsiteAcmeAccountDto account,
  ) async {
    final l10n = AppLocalizations.of(context);
    bool useProxy = account.useProxy;
    final saved = await pushFormPage<bool>(
      context,
      StatefulBuilder(
        builder: (pageContext, setState) => SimpleFormPage(
          title: l10n.action_edit,
          onSave: () async => Navigator.of(pageContext).pop(true),
          children: [
            SplitListGroup(
              children: [
                SplitListTile(title: l10n.websites_email, value: account.email),
                SplitListTile(
                  title: l10n.websites_acmeType,
                  value: account.type,
                ),
                if (account.url.isNotEmpty)
                  SplitListTile(
                    title: l10n.websites_caDirUrl,
                    value: account.url,
                  ),
              ],
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.websites_useProxy),
              value: useProxy,
              onChanged: (value) => setState(() => useProxy = value),
            ),
          ],
        ),
      ),
    );
    if (saved != true || !context.mounted) return;
    try {
      final repository = await ref.read(websiteRepositoryProvider.future);
      await repository.updateAcmeAccount({
        'id': account.id,
        'useProxy': useProxy,
      });
      ref.invalidate(_acmeProvider);
      if (!context.mounted) return;
      AppToast.success(context, l10n.action_saved);
    } catch (error) {
      if (!context.mounted) return;
      showErrorToast(context, error);
    }
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    WebsiteAcmeAccountDto account,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmSheet(
      context,
      title: l10n.action_delete,
      message: account.email,
      confirmLabel: l10n.action_delete,
    );
    if (!confirmed || !context.mounted) return;
    try {
      final repository = await ref.read(websiteRepositoryProvider.future);
      await repository.deleteAcmeAccount(account.id);
      ref.invalidate(_acmeProvider);
      if (!context.mounted) return;
      AppToast.success(context, l10n.action_done);
    } catch (error) {
      if (!context.mounted) return;
      showErrorToast(context, error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final accounts = ref.watch(_acmeProvider);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppTokens.s16),
          child: PrimaryButton(
            label: l10n.websites_addAcme,
            icon: TablerIcons.plus,
            onPressed: () => _add(context, ref),
          ),
        ),
        Expanded(
          child: AsyncStateView(
            value: accounts,
            onRetry: () => ref.invalidate(_acmeProvider),
            loading: const SkeletonList(itemCount: 4),
            isEmpty: (items) => items.isEmpty,
            empty: EmptyState(
              icon: TablerIcons.certificate,
              title: l10n.websites_noAcme,
              message: l10n.websites_noAcmeHint,
            ),
            builder: (items) => ListView.separated(
              padding: EdgeInsets.all(context.pagePadding),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppTokens.s8),
              itemBuilder: (context, index) {
                final item = items[index];
                return TonalCard(
                  child: Row(
                    children: [
                      const Icon(TablerIcons.certificate),
                      const SizedBox(width: AppTokens.s12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.email, style: AppTextStyles.titleS),
                            Text(
                              '${item.type} · ${item.url}',
                              style: AppTextStyles.caption.copyWith(
                                color: context.scheme.onSurfaceVariant,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.action_edit,
                        icon: const Icon(TablerIcons.edit),
                        onPressed: () => _edit(context, ref, item),
                      ),
                      IconButton(
                        tooltip: l10n.action_delete,
                        icon: Icon(
                          TablerIcons.trash,
                          color: context.appColors.danger,
                        ),
                        onPressed: () => _delete(context, ref, item),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _DnsTab extends ConsumerWidget {
  const _DnsTab({this.serverId = 0});

  final int serverId;

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final name = TextEditingController();
    final type = TextEditingController(text: 'alidns');
    final auth = TextEditingController(text: '{\n  "AccessKey": ""\n}');
    final saved = await pushFormPage<bool>(
      context,
      Builder(
        builder: (pageContext) => SimpleFormPage(
          title: l10n.websites_addDns,
          saveLabel: l10n.action_create,
          onSave: () async => Navigator.of(pageContext).pop(true),
          children: [
            AppTextField(controller: name, label: l10n.files_name),
            const SizedBox(height: AppTokens.s12),
            AppTextField(controller: type, label: l10n.websites_dnsType),
            const SizedBox(height: AppTokens.s12),
            AppTextField(
              controller: auth,
              label: l10n.websites_authorization,
              maxLines: 6,
            ),
          ],
        ),
      ),
    );
    final dnsName = name.text.trim();
    final dnsType = type.text.trim();
    final authText = auth.text.trim();
    name.dispose();
    type.dispose();
    auth.dispose();
    if (saved != true || !context.mounted || dnsName.isEmpty) return;
    try {
      final parsed = jsonDecode(authText);
      if (parsed is! Map<String, dynamic>) return;
      final repository = await ref.read(websiteRepositoryProvider.future);
      await repository.createDnsAccount(
        DnsAccountCreateReq(
          name: dnsName,
          type: dnsType,
          authorization: parsed,
        ),
      );
      ref.invalidate(_dnsProvider);
      if (!context.mounted) return;
      AppToast.success(context, l10n.action_done);
    } catch (error) {
      if (!context.mounted) return;
      showErrorToast(context, error);
    }
  }

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref,
    DnsAccountDto account,
  ) async {
    final l10n = AppLocalizations.of(context);
    final name = TextEditingController(text: account.name);
    final type = TextEditingController(text: account.type);
    final auth = TextEditingController(
      text: const JsonEncoder.withIndent('  ').convert(account.authorization),
    );
    final saved = await pushFormPage<bool>(
      context,
      Builder(
        builder: (pageContext) => SimpleFormPage(
          title: l10n.action_edit,
          onSave: () async => Navigator.of(pageContext).pop(true),
          children: [
            AppTextField(controller: name, label: l10n.files_name),
            const SizedBox(height: AppTokens.s12),
            AppTextField(controller: type, label: l10n.websites_dnsType),
            const SizedBox(height: AppTokens.s12),
            AppTextField(
              controller: auth,
              label: l10n.websites_authorization,
              maxLines: 6,
            ),
          ],
        ),
      ),
    );
    final dnsName = name.text.trim();
    final dnsType = type.text.trim();
    final authText = auth.text.trim();
    name.dispose();
    type.dispose();
    auth.dispose();
    if (saved != true || !context.mounted || dnsName.isEmpty) return;
    try {
      final parsed = jsonDecode(authText);
      if (parsed is! Map<String, dynamic>) return;
      final repository = await ref.read(websiteRepositoryProvider.future);
      await repository.updateDnsAccount({
        'id': account.id,
        'name': dnsName,
        'type': dnsType,
        'authorization': parsed,
      });
      ref.invalidate(_dnsProvider);
      if (!context.mounted) return;
      AppToast.success(context, l10n.action_saved);
    } catch (error) {
      if (!context.mounted) return;
      showErrorToast(context, error);
    }
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    DnsAccountDto account,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmSheet(
      context,
      title: l10n.action_delete,
      message: account.name,
      confirmLabel: l10n.action_delete,
    );
    if (!confirmed || !context.mounted) return;
    try {
      final repository = await ref.read(websiteRepositoryProvider.future);
      await repository.deleteDnsAccount(account.id);
      ref.invalidate(_dnsProvider);
      if (!context.mounted) return;
      AppToast.success(context, l10n.action_done);
    } catch (error) {
      if (!context.mounted) return;
      showErrorToast(context, error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final accounts = ref.watch(_dnsProvider);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppTokens.s16),
          child: PrimaryButton(
            label: l10n.websites_addDns,
            icon: TablerIcons.plus,
            onPressed: () => _add(context, ref),
          ),
        ),
        Expanded(
          child: AsyncStateView(
            value: accounts,
            onRetry: () => ref.invalidate(_dnsProvider),
            loading: const SkeletonList(itemCount: 4),
            isEmpty: (items) => items.isEmpty,
            empty: EmptyState(
              icon: TablerIcons.server,
              title: l10n.websites_noDns,
              message: l10n.websites_noDnsHint,
            ),
            builder: (items) => ListView.separated(
              padding: EdgeInsets.all(context.pagePadding),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppTokens.s8),
              itemBuilder: (context, index) {
                final item = items[index];
                return TonalCard(
                  child: Row(
                    children: [
                      const Icon(TablerIcons.server),
                      const SizedBox(width: AppTokens.s12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.name, style: AppTextStyles.titleS),
                            Text(
                              item.type,
                              style: AppTextStyles.caption.copyWith(
                                color: context.scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (serverId > 0)
                        IconButton(
                          tooltip: l10n.websites_dnsRecords,
                          icon: const Icon(TablerIcons.list_details),
                          onPressed: () => context.push(
                            '/s/$serverId/websites/dns/${item.id}?name=${Uri.encodeComponent(item.name)}',
                          ),
                        ),
                      IconButton(
                        tooltip: l10n.action_edit,
                        icon: const Icon(TablerIcons.edit),
                        onPressed: () => _edit(context, ref, item),
                      ),
                      IconButton(
                        tooltip: l10n.action_delete,
                        icon: Icon(
                          TablerIcons.trash,
                          color: context.appColors.danger,
                        ),
                        onPressed: () => _delete(context, ref, item),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _CaTab extends ConsumerWidget {
  const _CaTab();

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final name = TextEditingController();
    final cn = TextEditingController();
    final country = TextEditingController(text: 'CN');
    final org = TextEditingController();
    final saved = await pushFormPage<bool>(
      context,
      Builder(
        builder: (pageContext) => SimpleFormPage(
          title: l10n.websites_addCa,
          saveLabel: l10n.action_create,
          onSave: () async => Navigator.of(pageContext).pop(true),
          children: [
            AppTextField(controller: name, label: l10n.files_name),
            const SizedBox(height: AppTokens.s12),
            AppTextField(controller: cn, label: l10n.websites_commonName),
            const SizedBox(height: AppTokens.s12),
            AppTextField(controller: country, label: l10n.websites_country),
            const SizedBox(height: AppTokens.s12),
            AppTextField(controller: org, label: l10n.websites_organization),
          ],
        ),
      ),
    );
    final caName = name.text.trim();
    final commonName = cn.text.trim();
    final countryValue = country.text.trim();
    final organization = org.text.trim();
    name.dispose();
    cn.dispose();
    country.dispose();
    org.dispose();
    if (saved != true || !context.mounted || caName.isEmpty) return;
    try {
      final repository = await ref.read(websiteRepositoryProvider.future);
      await repository.createCa(
        CaCreateReq(
          name: caName,
          commonName: commonName,
          country: countryValue,
          organization: organization,
          organizationUnit: '',
          province: '',
          city: '',
          keyType: 'EC256',
        ),
      );
      ref.invalidate(_caProvider);
      if (!context.mounted) return;
      AppToast.success(context, l10n.action_done);
    } catch (error) {
      if (!context.mounted) return;
      showErrorToast(context, error);
    }
  }

  Future<void> _obtain(BuildContext context, WidgetRef ref, CaDto ca) async {
    final l10n = AppLocalizations.of(context);
    final domains = TextEditingController();
    final description = TextEditingController();
    final saved = await pushFormPage<bool>(
      context,
      Builder(
        builder: (pageContext) => SimpleFormPage(
          title: l10n.websites_obtainCa,
          saveLabel: l10n.action_continue,
          onSave: () async => Navigator.of(pageContext).pop(true),
          children: [
            AppTextField(
              controller: domains,
              label: l10n.websites_domains,
              hint: 'example.com',
            ),
            const SizedBox(height: AppTokens.s12),
            AppTextField(controller: description, label: l10n.websites_remark),
          ],
        ),
      ),
    );

    final domainValue = domains.text.trim();
    final note = description.text.trim();
    domains.dispose();
    description.dispose();
    if (saved != true || !context.mounted || domainValue.isEmpty) return;
    try {
      final repository = await ref.read(websiteRepositoryProvider.future);
      await repository.obtainCa(
        CaObtainReq(
          id: ca.id,
          domains: domainValue,
          keyType: ca.keyType,
          time: 1,
          unit: 'year',
          description: note,
          dir: '',
          shell: '',
          autoRenew: false,
          pushDir: false,
          execShell: false,
        ),
      );
      ref.invalidate(_caProvider);
      if (!context.mounted) return;
      AppToast.success(context, l10n.action_done);
    } catch (error) {
      if (!context.mounted) return;
      showErrorToast(context, error);
    }
  }

  Future<void> _importCa(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final name = TextEditingController();
    final certificate = TextEditingController();
    final privateKey = TextEditingController();
    final certificatePath = TextEditingController();
    final privateKeyPath = TextEditingController();
    var type = 'paste';
    final saved = await pushFormPage<bool>(
      context,
      StatefulBuilder(
        builder: (pageContext, setState) => SimpleFormPage(
          title: l10n.websites_importCa,
          saveLabel: l10n.action_import,
          onSave: () async => Navigator.of(pageContext).pop(true),
          children: [
            AppTextField(controller: name, label: l10n.websites_caName),
            const SizedBox(height: AppTokens.s12),
            DropdownButtonFormField<String>(
              initialValue: type,
              decoration: InputDecoration(labelText: l10n.websites_importType),
              items: [
                DropdownMenuItem(
                  value: 'paste',
                  child: Text(l10n.websites_importPaste),
                ),
                DropdownMenuItem(
                  value: 'local',
                  child: Text(l10n.websites_importLocal),
                ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => type = value);
              },
            ),
            const SizedBox(height: AppTokens.s12),
            if (type == 'paste') ...[
              AppTextField(
                controller: certificate,
                label: l10n.websites_certificatePem,
                maxLines: 6,
              ),
              const SizedBox(height: AppTokens.s12),
              AppTextField(
                controller: privateKey,
                label: l10n.websites_privateKeyPem,
                maxLines: 6,
              ),
            ] else ...[
              AppTextField(
                controller: certificatePath,
                label: l10n.websites_certificatePath,
              ),
              const SizedBox(height: AppTokens.s12),
              AppTextField(
                controller: privateKeyPath,
                label: l10n.websites_privateKeyPath,
              ),
            ],
          ],
        ),
      ),
    );
    final values = (
      name.text.trim(),
      certificate.text,
      privateKey.text,
      certificatePath.text.trim(),
      privateKeyPath.text.trim(),
    );
    name.dispose();
    certificate.dispose();
    privateKey.dispose();
    certificatePath.dispose();
    privateKeyPath.dispose();
    if (saved != true || !context.mounted || values.$1.isEmpty) return;
    try {
      final repository = await ref.read(websiteRepositoryProvider.future);
      await repository.importCa(
        name: values.$1,
        type: type,
        certificate: values.$2,
        privateKey: values.$3,
        certificatePath: values.$4,
        privateKeyPath: values.$5,
      );
      ref.invalidate(_caProvider);
      if (!context.mounted) return;
      AppToast.success(context, l10n.action_done);
    } catch (error) {
      if (!context.mounted) return;
      showErrorToast(context, error);
    }
  }

  Future<void> _uploadCa(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['zip'],
        withData: true,
      );
      final file = result?.files.firstOrNull;
      final bytes = file?.bytes;
      if (file == null || bytes == null || !context.mounted) return;
      final repository = await ref.read(websiteRepositoryProvider.future);
      await repository.uploadCa(fileName: file.name, bytes: bytes);
      ref.invalidate(_caProvider);
      if (!context.mounted) return;
      AppToast.success(context, l10n.action_done);
    } catch (error) {
      if (!context.mounted) return;
      showErrorToast(context, error);
    }
  }

  Future<void> _renew(BuildContext context, WidgetRef ref, CaDto ca) async {
    final l10n = AppLocalizations.of(context);
    try {
      final repository = await ref.read(websiteRepositoryProvider.future);
      final page = await repository.searchSsl({'page': 1, 'pageSize': 500});
      final sslIds = page.items
          .where((item) => item.caId == ca.id)
          .map((item) => item.id)
          .toList(growable: false);
      if (sslIds.isEmpty) {
        if (context.mounted) AppToast.warning(context, l10n.state_empty);
        return;
      }
      for (final sslId in sslIds) {
        await repository.renewCa(sslId);
      }
      ref.invalidate(_caProvider);
      if (!context.mounted) return;
      AppToast.success(context, l10n.action_done);
    } catch (error) {
      if (!context.mounted) return;
      showErrorToast(context, error);
    }
  }

  Future<void> _downloadCa(
    BuildContext context,
    WidgetRef ref,
    CaDto item,
  ) async {
    final l10n = AppLocalizations.of(context);
    try {
      final repository = await ref.read(websiteRepositoryProvider.future);
      final response = await repository.downloadCa(item.id);
      final raw = response.data;
      final bytes = raw is List<int> ? Uint8List.fromList(raw) : null;
      if (bytes == null) return;
      final path = await FilePicker.saveFile(
        fileName: '${item.name.isEmpty ? 'ca-${item.id}' : item.name}.zip',
        bytes: bytes,
      );
      if (path == null || !context.mounted) return;
      AppToast.success(context, l10n.websites_downloaded(path));
    } catch (error) {
      if (!context.mounted) return;
      showErrorToast(context, error);
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, CaDto ca) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmSheet(
      context,
      title: l10n.action_delete,
      message: ca.name,
      confirmLabel: l10n.action_delete,
    );
    if (!confirmed || !context.mounted) return;
    try {
      final repository = await ref.read(websiteRepositoryProvider.future);
      await repository.deleteCa(ca.id);
      ref.invalidate(_caProvider);
      if (!context.mounted) return;
      AppToast.success(context, l10n.action_done);
    } catch (error) {
      if (!context.mounted) return;
      showErrorToast(context, error);
    }
  }

  Future<void> _showDetail(
    BuildContext context,
    WidgetRef ref,
    CaDto item,
  ) async {
    final l10n = AppLocalizations.of(context);
    try {
      final repository = await ref.read(websiteRepositoryProvider.future);
      final detail = await repository.getCaDetail(item.id);
      if (!context.mounted) return;
      await showAppSheet<void>(
        context: context,
        builder: (sheetContext) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    detail.name.isEmpty ? 'CA #${detail.id}' : detail.name,
                    style: AppTextStyles.titleL,
                  ),
                ),
                IconButton(
                  tooltip: l10n.action_close,
                  onPressed: () => Navigator.of(sheetContext).pop(),
                  icon: const Icon(TablerIcons.x),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.s12),
            SplitListGroup(
              children: [
                SplitListTile(
                  title: l10n.websites_commonName,
                  value: detail.commonName,
                ),
                SplitListTile(
                  title: l10n.websites_country,
                  value: detail.country,
                ),
                SplitListTile(
                  title: l10n.websites_organization,
                  value: detail.organization,
                ),
                SplitListTile(
                  title: l10n.websites_organizationUnit,
                  value: detail.organizationUnit,
                ),
                SplitListTile(
                  title: l10n.websites_province,
                  value: detail.province,
                ),
                SplitListTile(title: l10n.websites_city, value: detail.city),
                SplitListTile(
                  title: l10n.websites_keyType,
                  value: detail.keyType,
                ),
              ],
            ),
          ],
        ),
      );
    } catch (error) {
      if (!context.mounted) return;
      showErrorToast(context, error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final accounts = ref.watch(_caProvider);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppTokens.s16),
          child: Column(
            children: [
              PrimaryButton(
                label: l10n.websites_addCa,
                icon: TablerIcons.plus,
                onPressed: () => _add(context, ref),
              ),
              const SizedBox(height: AppTokens.s8),
              Row(
                children: [
                  Expanded(
                    child: SecondaryButton(
                      label: l10n.websites_importCa,
                      icon: TablerIcons.file_import,
                      onPressed: () => _importCa(context, ref),
                    ),
                  ),
                  const SizedBox(width: AppTokens.s8),
                  Expanded(
                    child: SecondaryButton(
                      label: l10n.websites_uploadCa,
                      icon: TablerIcons.upload,
                      onPressed: () => _uploadCa(context, ref),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: AsyncStateView(
            value: accounts,
            onRetry: () => ref.invalidate(_caProvider),
            loading: const SkeletonList(itemCount: 4),
            isEmpty: (items) => items.isEmpty,
            empty: EmptyState(
              icon: TablerIcons.shield,
              title: l10n.websites_noCa,
              message: l10n.websites_noCaHint,
            ),
            builder: (items) => ListView.separated(
              padding: EdgeInsets.all(context.pagePadding),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppTokens.s8),
              itemBuilder: (context, index) {
                final item = items[index];
                return TonalCard(
                  onTap: () => _showDetail(context, ref, item),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(TablerIcons.shield),
                          const SizedBox(width: AppTokens.s12),
                          Expanded(
                            child: Text(item.name, style: AppTextStyles.titleS),
                          ),
                        ],
                      ),
                      Text(
                        '${item.commonName} · ${item.keyType}',
                        style: AppTextStyles.caption.copyWith(
                          color: context.scheme.onSurfaceVariant,
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => _downloadCa(context, ref, item),
                            child: Text(l10n.websites_downloadCa),
                          ),
                          TextButton(
                            onPressed: () => _obtain(context, ref, item),
                            child: Text(l10n.websites_obtainCa),
                          ),
                          TextButton(
                            onPressed: () => _renew(context, ref, item),
                            child: Text(l10n.websites_renewCa),
                          ),
                          TextButton(
                            style: TextButton.styleFrom(
                              foregroundColor: context.appColors.danger,
                            ),
                            onPressed: () => _delete(context, ref, item),
                            child: Text(l10n.action_delete),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
