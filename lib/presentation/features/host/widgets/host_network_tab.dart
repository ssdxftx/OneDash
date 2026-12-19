import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../data/dto/host/host_network_dto.dart';
import '../../../../data/repositories_impl/host_repository_impl.dart';
import '../../../common/components/app_text_field.dart';
import '../../../common/components/app_toast.dart';
import '../../../common/components/bottom_sheet_surface.dart';
import '../../../common/components/simple_form_page.dart';
import '../../../common/components/tonal_card.dart';
import '../../../common/states/error_toast.dart';

/// 主机网络配置：查看网卡地址与路由，支持 v2.6.1 的新增/删除接口。
class HostNetworkTab extends ConsumerStatefulWidget {
  const HostNetworkTab({super.key, required this.serverId});

  final int serverId;

  @override
  ConsumerState<HostNetworkTab> createState() => _HostNetworkTabState();
}

class _HostNetworkTabState extends ConsumerState<HostNetworkTab> {
  HostNetworkOverview? _overview;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final repository = await ref.read(
        hostRepositoryProvider(widget.serverId).future,
      );
      final overview = await repository.getHostNetworkOverview();
      if (!mounted) return;
      setState(() => _overview = overview);
    } catch (error) {
      if (!mounted) return;
      showErrorToast(context, error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _deleteAddress(
    HostNetworkInterface networkInterface,
    HostNetworkAddress address,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmSheet(
      context,
      title: l10n.host_networkDeleteAddress,
      message: l10n.host_networkConfirm(networkInterface.name),
      confirmLabel: l10n.action_delete,
      danger: true,
      requireText: networkInterface.name,
    );
    if (!confirmed || !mounted) return;
    try {
      final repository = await ref.read(
        hostRepositoryProvider(widget.serverId).future,
      );
      await repository.deleteHostNetworkAddress(
        interfaceName: networkInterface.name,
        address: address.address,
      );
      if (!mounted) return;
      AppToast.success(context, l10n.host_networkAddressDeleted);
      await _load();
    } catch (error) {
      if (!mounted) return;
      showErrorToast(context, error);
    }
  }

  Future<void> _addRoute() async {
    final l10n = AppLocalizations.of(context);
    final interfaces = _overview?.interfaces
            .where((i) => i.name.isNotEmpty)
            .toList(growable: false) ??
        const <HostNetworkInterface>[];
    if (interfaces.isEmpty) return;
    final destination = TextEditingController();
    final gateway = TextEditingController();
    final metric = TextEditingController(text: '0');
    String family = 'IPv4';
    String selected = interfaces.first.name;
    final route = await pushFormPage<HostNetworkRoute>(
      context,
      StatefulBuilder(
        builder: (pageContext, setPageState) => SimpleFormPage(
          title: l10n.host_networkAddRoute,
          onSave: () async {
            if (destination.text.trim().isEmpty) {
              AppToast.warning(pageContext, l10n.field_required);
              return;
            }
            Navigator.of(pageContext).pop(
              HostNetworkRoute(
                destination: destination.text.trim(),
                gateway: gateway.text.trim(),
                interface: selected,
                family: family,
                metric: int.tryParse(metric.text.trim()) ?? 0,
              ),
            );
          },
          children: [
            AppTextField(
              controller: destination,
              label: l10n.host_networkDestination,
              hint: '10.0.0.0/24',
            ),
            const SizedBox(height: AppTokens.s16),
            AppTextField(
              controller: gateway,
              label: l10n.host_networkGateway,
              hint: '192.168.1.1',
            ),
            const SizedBox(height: AppTokens.s16),
            DropdownButtonFormField<String>(
              initialValue: selected,
              decoration: InputDecoration(labelText: l10n.host_networkInterface),
              items: interfaces
                  .map(
                    (e) => DropdownMenuItem(
                      value: e.name,
                      child: Text(e.name),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setPageState(() => selected = value);
              },
            ),
            const SizedBox(height: AppTokens.s16),
            DropdownButtonFormField<String>(
              initialValue: family,
              decoration: InputDecoration(labelText: l10n.host_networkFamily),
              items: const [
                DropdownMenuItem(value: 'IPv4', child: Text('IPv4')),
                DropdownMenuItem(value: 'IPv6', child: Text('IPv6')),
              ],
              onChanged: (value) {
                if (value != null) setPageState(() => family = value);
              },
            ),
            const SizedBox(height: AppTokens.s16),
            AppTextField(
              controller: metric,
              label: l10n.host_networkMetric,
              keyboardType: TextInputType.number,
            ),
          ],
        ),
      ),
    );
    destination.dispose();
    gateway.dispose();
    metric.dispose();
    if (route == null || !mounted) return;
    try {
      final repository = await ref.read(
        hostRepositoryProvider(widget.serverId).future,
      );
      final check = await repository.checkHostNetworkRoute(route);
      if (!mounted) return;
      final checkMessage = check.message.isNotEmpty
          ? check.message
          : check.reachable
          ? l10n.host_networkReachable
          : l10n.host_networkUnreachable;
      final confirmed = await showConfirmSheet(
        context,
        title: l10n.host_networkCheck,
        message: checkMessage,
        confirmLabel: l10n.action_confirm,
        danger: !check.reachable,
      );
      if (!confirmed || !mounted) return;
      await repository.addHostNetworkRoute(route);
      if (!mounted) return;
      AppToast.success(context, l10n.host_networkRouteAdded);
      await _load();
    } catch (error) {
      if (!mounted) return;
      showErrorToast(context, error);
    }
  }

  Future<void> _deleteRoute(HostNetworkRoute route) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmSheet(
      context,
      title: l10n.host_networkDeleteRoute,
      message: l10n.host_networkConfirm(route.interface),
      confirmLabel: l10n.action_delete,
      danger: true,
      requireText: route.interface,
    );
    if (!confirmed || !mounted) return;
    try {
      final repository = await ref.read(
        hostRepositoryProvider(widget.serverId).future,
      );
      await repository.deleteHostNetworkRoute(route);
      if (!mounted) return;
      AppToast.success(context, l10n.host_networkRouteDeleted);
      await _load();
    } catch (error) {
      if (!mounted) return;
      showErrorToast(context, error);
    }
  }

  Future<void> _checkAllRoutes() async {
    final l10n = AppLocalizations.of(context);
    final routes = _overview?.routes ?? const <HostNetworkRoute>[];
    if (routes.isEmpty) return;
    try {
      final repository = await ref.read(
        hostRepositoryProvider(widget.serverId).future,
      );
      final checks = await repository.checkHostNetworkRoutes(routes);
      if (!mounted) return;
      await showAppSheet<void>(
        context: context,
        builder: (sheetContext) => SizedBox(
          height: MediaQuery.sizeOf(sheetContext).height * 0.7,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.host_networkCheckAll,
                  style: AppTextStyles.titleM),
              const SizedBox(height: AppTokens.s12),
              Expanded(
                child: ListView.separated(
                  itemCount: routes.length,
                  separatorBuilder: (_, _) =>
                      const Divider(height: AppTokens.s16),
                  itemBuilder: (_, index) {
                    final route = routes[index];
                    final check = index < checks.length
                        ? checks[index]
                        : const HostNetworkRouteCheck();
                    final message = check.message.isNotEmpty
                        ? check.message
                        : check.reachable
                        ? l10n.host_networkReachable
                        : l10n.host_networkUnreachable;
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(route.destination),
                      subtitle: Text(message),
                      trailing: Icon(
                        check.reachable
                            ? TablerIcons.circle_check
                            : TablerIcons.circle_x,
                        color: check.reachable
                            ? sheetContext.appColors.success
                            : sheetContext.appColors.danger,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      showErrorToast(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final overview = _overview;
    if (_loading && overview == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final supported = overview?.persistence.supported ?? false;
    final interfaces = overview?.interfaces ?? const <HostNetworkInterface>[];
    final routes = overview?.routes ?? const <HostNetworkRoute>[];
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: EdgeInsets.all(context.pagePadding),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.host_network,
                  style: AppTextStyles.titleL,
                ),
              ),
              IconButton(
                tooltip: l10n.action_refresh,
                onPressed: _load,
                icon: const Icon(TablerIcons.refresh),
              ),
            ],
          ),
          if (overview != null && !supported)
            Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.s12),
              child: TonalCard(
                child: Row(
                  children: [
                    Icon(TablerIcons.alert_triangle,
                        color: context.appColors.warning),
                    const SizedBox(width: AppTokens.s12),
                    Expanded(
                      child: Text(
                        l10n.host_networkPersistenceUnsupported(
                          overview.persistence.reason,
                        ),
                        style: AppTextStyles.bodyS,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (interfaces.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppTokens.s24),
              child: Center(child: Text(l10n.host_networkNoInterfaces)),
            )
          else
            for (final item in interfaces) ...[
              TonalCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(TablerIcons.network),
                        const SizedBox(width: AppTokens.s8),
                        Expanded(
                          child: Text(item.name, style: AppTextStyles.titleM),
                        ),
                        Text(
                          '${item.state}${item.linkState.isEmpty ? '' : ' · ${item.linkState}'}',
                          style: AppTextStyles.caption,
                        ),
                        if (supported && item.name.isNotEmpty)
                          IconButton(
                            tooltip: l10n.host_networkAddAddress,
                            onPressed: () {
                              _addAddressFor(item.name);
                            },
                            icon: const Icon(TablerIcons.plus),
                          ),
                      ],
                    ),
                    if (item.mac.isNotEmpty || item.mtu > 0)
                      Padding(
                        padding: const EdgeInsets.only(top: AppTokens.s4),
                        child: Text(
                          [
                            if (item.mac.isNotEmpty)
                              '${l10n.host_networkMac}: ${item.mac}',
                            if (item.mtu > 0)
                              '${l10n.host_networkMtu}: ${item.mtu}',
                          ].join(' · '),
                          style: AppTextStyles.caption,
                        ),
                      ),
                    const SizedBox(height: AppTokens.s8),
                    Text(
                      l10n.host_networkAddresses,
                      style: AppTextStyles.caption.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    for (final address in item.addresses)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppTokens.s4,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(address.address),
                                  if (address.family.isNotEmpty ||
                                      address.scope.isNotEmpty)
                                    Text(
                                      [
                                        if (address.family.isNotEmpty)
                                          address.family,
                                        if (address.scope.isNotEmpty)
                                          address.scope,
                                        if (address.managed)
                                          l10n.host_networkManaged,
                                        if (address.applied)
                                          l10n.host_networkApplied,
                                        if (address.reason.isNotEmpty)
                                          address.reason,
                                      ].join(' · '),
                                      style: AppTextStyles.caption,
                                    ),
                                ],
                              ),
                            ),
                            if (supported && address.editable)
                              IconButton(
                                tooltip: l10n.host_networkDeleteAddress,
                                onPressed: () =>
                                    _deleteAddress(item, address),
                                icon: const Icon(TablerIcons.trash),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppTokens.s12),
            ],
          const SizedBox(height: AppTokens.s8),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.host_networkRoutes,
                  style: AppTextStyles.titleM,
                ),
              ),
              if (supported && interfaces.isNotEmpty)
                TextButton.icon(
                  onPressed: _addRoute,
                  icon: const Icon(TablerIcons.plus),
                  label: Text(l10n.host_networkAdd),
                ),
              if (routes.isNotEmpty)
                TextButton.icon(
                  onPressed: _checkAllRoutes,
                  icon: const Icon(TablerIcons.circle_check),
                  label: Text(l10n.host_networkCheckAll),
                ),
            ],
          ),
          if (routes.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppTokens.s24),
              child: Center(child: Text(l10n.host_networkNoRoutes)),
            )
          else
            for (final route in routes)
              TonalCard(
                child: Row(
                  children: [
                    const Icon(TablerIcons.arrows_split),
                    const SizedBox(width: AppTokens.s12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            route.destination,
                            style: AppTextStyles.bodyM,
                          ),
                          Text(
                            [
                              if (route.gateway.isNotEmpty)
                                '${l10n.host_networkGateway}: ${route.gateway}',
                              if (route.interface.isNotEmpty)
                                '${l10n.host_networkInterface}: ${route.interface}',
                              if (route.metric > 0)
                                '${l10n.host_networkMetric}: ${route.metric}',
                              route.family,
                              if (route.readOnly) l10n.host_networkReadOnly,
                              if (route.managed) l10n.host_networkManaged,
                              if (route.protocol.isNotEmpty) route.protocol,
                            ].join(' · '),
                            style: AppTextStyles.caption,
                          ),
                        ],
                      ),
                    ),
                    if (supported &&
                        route.editable &&
                        !route.readOnly &&
                        route.interface.isNotEmpty)
                      IconButton(
                        tooltip: l10n.host_networkDeleteRoute,
                        onPressed: () => _deleteRoute(route),
                        icon: const Icon(TablerIcons.trash),
                      ),
                  ],
                ),
              ),
        ],
      ),
    );
  }

  Future<void> _addAddressFor(String interfaceName) async {
    final l10n = AppLocalizations.of(context);
    final address = TextEditingController();
    final result = await pushFormPage<String>(
      context,
      Builder(
        builder: (pageContext) => SimpleFormPage(
          title: l10n.host_networkAddAddress,
          onSave: () async {
            if (address.text.trim().isEmpty) {
              AppToast.warning(pageContext, l10n.field_required);
              return;
            }
            Navigator.of(pageContext).pop(address.text.trim());
          },
          children: [
            Text(
              '${l10n.host_networkInterface}: $interfaceName',
              style: AppTextStyles.caption,
            ),
            const SizedBox(height: AppTokens.s8),
            AppTextField(
              controller: address,
              label: l10n.host_networkAddresses,
              hint: '192.168.1.100/24',
            ),
          ],
        ),
      ),
    );
    address.dispose();
    if (result == null || !mounted) return;
    final confirmed = await showConfirmSheet(
      context,
      title: l10n.host_networkAddAddress,
      message: l10n.host_networkConfirm(interfaceName),
      confirmLabel: l10n.action_confirm,
      requireText: interfaceName,
    );
    if (!confirmed || !mounted) return;
    try {
      final repository = await ref.read(
        hostRepositoryProvider(widget.serverId).future,
      );
      await repository.addHostNetworkAddress(
        interfaceName: interfaceName,
        address: result,
      );
      if (!mounted) return;
      AppToast.success(context, l10n.host_networkAddressAdded);
      await _load();
    } catch (error) {
      if (!mounted) return;
      showErrorToast(context, error);
    }
  }
}
