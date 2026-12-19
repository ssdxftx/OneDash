import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../data/dto/website/website_dns_record_dtos.dart';
import '../../../../data/repositories_impl/website_repository_impl.dart';
import '../../../common/components/app_bar_large.dart';
import '../../../common/components/app_text_field.dart';
import '../../../common/components/app_toast.dart';
import '../../../common/components/bottom_sheet_surface.dart';
import '../../../common/components/buttons.dart';
import '../../../common/components/simple_form_page.dart';
import '../../../common/components/status_pill.dart';
import '../../../common/components/tonal_card.dart';
import '../../../common/states/error_toast.dart';

/// 单个 DNS 账号的区域/解析记录管理页。
class WebsiteDnsRecordsPage extends ConsumerStatefulWidget {
  const WebsiteDnsRecordsPage({
    super.key,
    required this.accountId,
    required this.accountName,
  });

  final int accountId;
  final String accountName;

  @override
  ConsumerState<WebsiteDnsRecordsPage> createState() =>
      _WebsiteDnsRecordsPageState();
}

class _WebsiteDnsRecordsPageState extends ConsumerState<WebsiteDnsRecordsPage> {
  List<WebsiteDnsZoneDto> _zones = [];
  WebsiteDnsZoneDto? _zone;
  List<WebsiteDnsRecordDto> _records = [];
  bool _loadingZones = true;
  bool _loadingRecords = false;
  Object? _error;
  int _recordsGeneration = 0;

  @override
  void initState() {
    super.initState();
    _loadZones();
  }

  Future<void> _loadZones() async {
    setState(() {
      _loadingZones = true;
      _error = null;
    });
    try {
      final repository = await ref.read(websiteRepositoryProvider.future);
      final zones = await repository.listWebsiteDnsZones(widget.accountId);
      if (!mounted) return;
      final selected = _zone;
      setState(() {
        _zones = zones;
        _zone = selected == null
            ? (zones.isEmpty ? null : zones.first)
            : zones.firstWhere(
                (zone) => zone.id == selected.id,
                orElse: () => zones.isEmpty ? selected : zones.first,
              );
        if (zones.isEmpty) _zone = null;
        _loadingZones = false;
      });
      if (_zone != null) await _loadRecords();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error;
        _loadingZones = false;
      });
    }
  }

  Future<void> _loadRecords() async {
    final zone = _zone;
    if (zone == null) {
      if (!mounted) return;
      setState(() => _records = []);
      return;
    }
    final generation = ++_recordsGeneration;
    setState(() => _loadingRecords = true);
    try {
      final repository = await ref.read(websiteRepositoryProvider.future);
      final records = await repository.searchWebsiteDnsRecords(
        accountId: widget.accountId,
        zoneId: zone.id,
        zoneName: zone.name,
      );
      if (!mounted || generation != _recordsGeneration) return;
      setState(() {
        if (_zone?.id == zone.id) _records = records;
        _loadingRecords = false;
      });
    } catch (error) {
      if (!mounted || generation != _recordsGeneration) return;
      setState(() => _loadingRecords = false);
      showErrorToast(context, error);
    }
  }

  Future<void> _editRecord(WebsiteDnsRecordDto? record) async {
    final l10n = AppLocalizations.of(context);
    final zone = _zone;
    if (zone == null) return;
    final req = await pushFormPage<WebsiteDnsRecordOperateReq>(
      context,
      Builder(builder: (pageContext) => _DnsRecordForm(accountId: widget.accountId, zone: zone, record: record)),
    );
    if (req == null || !mounted) return;
    try {
      final repository = await ref.read(websiteRepositoryProvider.future);
      if (record == null) {
        await repository.createWebsiteDnsRecord(req);
      } else {
        await repository.updateWebsiteDnsRecord(req);
      }
      if (!mounted) return;
      AppToast.success(context, l10n.websites_dnsSaved);
      await _loadRecords();
    } catch (error) {
      if (!mounted) return;
      showErrorToast(context, error);
    }
  }

  Future<void> _deleteRecord(WebsiteDnsRecordDto record) async {
    final l10n = AppLocalizations.of(context);
    final zone = _zone;
    if (zone == null) return;
    if (record.deleteProtected || record.readOnly) {
      AppToast.warning(
        context,
        record.deleteProtected
            ? l10n.websites_dnsDeleteProtected
            : l10n.websites_dnsReadOnly,
      );
      return;
    }
    final confirmed = await showConfirmSheet(
      context,
      title: l10n.websites_dnsRecordDelete,
      message: l10n.websites_dnsRecordDeleteConfirm(record.name),
      confirmLabel: l10n.action_delete,
      danger: true,
    );
    if (!confirmed || !mounted) return;
    try {
      final repository = await ref.read(websiteRepositoryProvider.future);
      await repository.deleteWebsiteDnsRecord(
        WebsiteDnsRecordDeleteReq(
          accountId: widget.accountId,
          zoneId: zone.id,
          zoneName: zone.name,
          id: record.id,
          name: record.name,
          type: record.type,
        ),
      );
      if (!mounted) return;
      AppToast.success(context, l10n.websites_dnsDeleted);
      await _loadRecords();
    } catch (error) {
      if (!mounted) return;
      showErrorToast(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = context.scheme;
    return Scaffold(
      appBar: AppBarLarge(
        title: widget.accountName,
        subtitle: l10n.websites_dnsRecords,
        actions: [
          IconButton(
            tooltip: l10n.action_refresh,
            icon: const Icon(TablerIcons.refresh),
            onPressed: _loadingZones ? null : _loadRecords,
          ),
          IconButton(
            tooltip: l10n.websites_dnsRecordAdd,
            icon: const Icon(TablerIcons.plus),
            onPressed: _zone == null ? null : () => _editRecord(null),
          ),
        ],
      ),
      body: _loadingZones
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(AppTokens.s24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('${_error!}', textAlign: TextAlign.center),
                    const SizedBox(height: AppTokens.s16),
                    PrimaryButton(
                      label: l10n.action_retry,
                      onPressed: _loadZones,
                    ),
                  ],
                ),
              ),
            )
          : _zones.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(AppTokens.s24),
                child: Text(l10n.websites_dnsNoZones, textAlign: TextAlign.center),
              ),
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppTokens.s16,
                    AppTokens.s8,
                    AppTokens.s16,
                    AppTokens.s8,
                  ),
                  child: DropdownButtonFormField<WebsiteDnsZoneDto>(
                    initialValue: _zone,
                    decoration: InputDecoration(
                      labelText: l10n.websites_dnsZone,
                      border: const OutlineInputBorder(),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppTokens.s12,
                      ),
                    ),
                    items: _zones
                        .map(
                          (zone) => DropdownMenuItem(
                            value: zone,
                            child: Text(zone.name, overflow: TextOverflow.ellipsis),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: (zone) {
                      if (zone == null) return;
                      setState(() => _zone = zone);
                      _loadRecords();
                    },
                  ),
                ),
                Expanded(
                  child: _loadingRecords
                      ? const Center(child: CircularProgressIndicator())
                      : _records.isEmpty
                      ? Center(child: Text(l10n.websites_dnsNoRecords))
                      : ListView.separated(
                          padding: EdgeInsets.all(context.pagePadding),
                          itemCount: _records.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: AppTokens.s8),
                          itemBuilder: (context, index) {
                            final record = _records[index];
                            return TonalCard(
                              onTap: record.readOnly
                                  ? null
                                  : () => _editRecord(record),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  StatusPill(
                                    label: record.type,
                                    tone: context.appColors.info,
                                    dense: true,
                                  ),
                                  const SizedBox(width: AppTokens.s8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          record.name.isEmpty
                                              ? '@'
                                              : record.name,
                                          style: AppTextStyles.titleS,
                                        ),
                                        const SizedBox(height: AppTokens.s4),
                                        Text(
                                          record.value,
                                          style: AppTextStyles.bodyS,
                                        ),
                                        if (record.ttl >= 0 ||
                                            record.priority >= 0 ||
                                            record.remark.isNotEmpty)
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              top: AppTokens.s4,
                                            ),
                                            child: Text(
                                              [
                                                if (record.ttl >= 0)
                                                  'TTL ${record.ttl}',
                                                if (record.priority >= 0)
                                                  '${l10n.websites_dnsRecordPriority} ${record.priority}',
                                                if (record.remark.isNotEmpty)
                                                  record.remark,
                                              ].join(' · '),
                                              style: AppTextStyles.caption
                                                  .copyWith(
                                                    color: scheme
                                                        .onSurfaceVariant,
                                                  ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  if (!record.deleteProtected && !record.readOnly)
                                    IconButton(
                                      tooltip: l10n.websites_dnsRecordDelete,
                                      icon: Icon(
                                        TablerIcons.trash,
                                        color: context.appColors.danger,
                                      ),
                                      onPressed: () => _deleteRecord(record),
                                    ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}

class _DnsRecordForm extends StatefulWidget {
  const _DnsRecordForm({
    required this.accountId,
    required this.zone,
    required this.record,
  });

  final int accountId;
  final WebsiteDnsZoneDto zone;
  final WebsiteDnsRecordDto? record;

  @override
  State<_DnsRecordForm> createState() => _DnsRecordFormState();
}

class _DnsRecordFormState extends State<_DnsRecordForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _value;
  late final TextEditingController _ttl;
  late final TextEditingController _priority;
  late final TextEditingController _remark;
  late String _type;
  late bool _proxied;

  static const _types = [
    'A',
    'AAAA',
    'CNAME',
    'TXT',
    'MX',
    'NS',
    'SRV',
    'CAA',
    'PTR',
  ];

  @override
  void initState() {
    super.initState();
    final record = widget.record;
    _name = TextEditingController(text: record?.name ?? '');
    _value = TextEditingController(text: record?.value ?? '');
    _ttl = TextEditingController(
      text: (record?.ttl ?? -1) >= 0 ? '${record!.ttl}' : '',
    );
    _priority = TextEditingController(
      text: (record?.priority ?? -1) >= 0 ? '${record!.priority}' : '',
    );
    _remark = TextEditingController(text: record?.remark ?? '');
    _type = record?.type.isNotEmpty == true ? record!.type : 'A';
    _proxied = record?.proxied ?? false;
  }

  @override
  void dispose() {
    _name.dispose();
    _value.dispose();
    _ttl.dispose();
    _priority.dispose();
    _remark.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final record = widget.record;
    final types = _types.contains(_type) ? _types : [_type, ..._types];
    return SimpleFormPage(
      title: record == null
          ? l10n.websites_dnsRecordAdd
          : l10n.websites_dnsRecordEdit,
      saveLabel: l10n.action_save,
      formKey: _formKey,
      onSave: () async {
        if (!(_formKey.currentState?.validate() ?? false)) return;
        final req = WebsiteDnsRecordOperateReq(
          accountId: widget.accountId,
          zoneId: widget.zone.id,
          zoneName: widget.zone.name,
          id: record?.id ?? '',
          name: _name.text.trim(),
          type: _type,
          value: _value.text.trim(),
          ttl: int.tryParse(_ttl.text.trim()),
          priority: int.tryParse(_priority.text.trim()),
          proxied: _proxied,
          remark: _remark.text.trim(),
        );
        if (!context.mounted) return;
        Navigator.of(context).pop(req);
      },
      children: [
        DropdownButtonFormField<String>(
          initialValue: _type,
          decoration: InputDecoration(labelText: l10n.websites_dnsRecordType),
          items: types
              .map((type) => DropdownMenuItem(value: type, child: Text(type)))
              .toList(growable: false),
          onChanged: (value) {
            if (value != null) setState(() => _type = value);
          },
        ),
        const SizedBox(height: AppTokens.s12),
        AppTextField(
          controller: _name,
          label: l10n.websites_dnsRecordName,
        ),
        const SizedBox(height: AppTokens.s12),
        AppTextField(
          controller: _value,
          label: l10n.websites_dnsRecordValue,
          validator: (value) =>
              (value ?? '').trim().isEmpty ? l10n.field_required : null,
        ),
        const SizedBox(height: AppTokens.s12),
        AppTextField(
          controller: _ttl,
          label: l10n.websites_dnsRecordTtl,
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: AppTokens.s12),
        AppTextField(
          controller: _priority,
          label: l10n.websites_dnsRecordPriority,
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: AppTokens.s12),
        AppTextField(
          controller: _remark,
          label: l10n.websites_dnsRecordRemark,
        ),
        const SizedBox(height: AppTokens.s12),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.websites_dnsProxied),
          value: _proxied,
          onChanged: (value) => setState(() => _proxied = value),
        ),
      ],
    );
  }
}
