/// 主机网络概览与变更相关 DTO（1Panel v2.6.1 `/hosts/network*`）。
class HostNetworkPersistence {
  const HostNetworkPersistence({
    this.supported = false,
    this.os = '',
    this.reason = '',
  });

  factory HostNetworkPersistence.fromJson(Map<String, dynamic> json) =>
      HostNetworkPersistence(
        supported: json['supported'] == true,
        os: '${json['os'] ?? ''}',
        reason: '${json['reason'] ?? ''}',
      );

  final bool supported;
  final String os;
  final String reason;
}

class HostNetworkAddress {
  const HostNetworkAddress({
    this.editable = false,
    this.reason = '',
    this.address = '',
    this.family = '',
    this.scope = '',
    this.managed = false,
    this.applied = false,
  });

  factory HostNetworkAddress.fromJson(Map<String, dynamic> json) =>
      HostNetworkAddress(
        editable: json['editable'] == true,
        reason: '${json['reason'] ?? ''}',
        address: '${json['address'] ?? ''}',
        family: '${json['family'] ?? ''}',
        scope: '${json['scope'] ?? ''}',
        managed: json['managed'] == true,
        applied: json['applied'] == true,
      );

  final bool editable;
  final String reason;
  final String address;
  final String family;
  final String scope;
  final bool managed;
  final bool applied;
}

class HostNetworkInterface {
  const HostNetworkInterface({
    this.backend = '',
    this.reason = '',
    this.index = 0,
    this.name = '',
    this.state = '',
    this.linkState = '',
    this.mac = '',
    this.mtu = 0,
    this.flags = const [],
    this.addresses = const [],
  });

  factory HostNetworkInterface.fromJson(Map<String, dynamic> json) =>
      HostNetworkInterface(
        backend: '${json['backend'] ?? ''}',
        reason: '${json['reason'] ?? ''}',
        index: _intOf(json['index']),
        name: '${json['name'] ?? ''}',
        state: '${json['state'] ?? ''}',
        linkState: '${json['linkState'] ?? ''}',
        mac: '${json['mac'] ?? ''}',
        mtu: _intOf(json['mtu']),
        flags: _stringsOf(json['flags']),
        addresses: _listOf(
          json['addresses'],
          HostNetworkAddress.fromJson,
        ),
      );

  final String backend;
  final String reason;
  final int index;
  final String name;
  final String state;
  final String linkState;
  final String mac;
  final int mtu;
  final List<String> flags;
  final List<HostNetworkAddress> addresses;
}

class HostNetworkRouteNextHop {
  const HostNetworkRouteNextHop({
    this.gateway = '',
    this.interface = '',
    this.weight = 0,
  });

  factory HostNetworkRouteNextHop.fromJson(Map<String, dynamic> json) =>
      HostNetworkRouteNextHop(
        gateway: '${json['gateway'] ?? ''}',
        interface: '${json['interface'] ?? ''}',
        weight: _intOf(json['weight']),
      );

  final String gateway;
  final String interface;
  final int weight;

  Map<String, dynamic> toJson() => {
    'gateway': gateway,
    'interface': interface,
    'weight': weight,
  };
}

class HostNetworkRoute {
  const HostNetworkRoute({
    this.editable = false,
    this.reason = '',
    this.source = '',
    this.destination = '',
    this.gateway = '',
    this.interface = '',
    this.metric = 0,
    this.table = '',
    this.protocol = '',
    this.scope = '',
    this.family = 'IPv4',
    this.readOnly = false,
    this.nextHops = const [],
    this.managed = false,
    this.applied = false,
  });

  factory HostNetworkRoute.fromJson(Map<String, dynamic> json) =>
      HostNetworkRoute(
        editable: json['editable'] == true,
        reason: '${json['reason'] ?? ''}',
        source: '${json['source'] ?? ''}',
        destination: '${json['destination'] ?? ''}',
        gateway: '${json['gateway'] ?? ''}',
        interface: '${json['interface'] ?? ''}',
        metric: _intOf(json['metric']),
        table: '${json['table'] ?? ''}',
        protocol: '${json['protocol'] ?? ''}',
        scope: '${json['scope'] ?? ''}',
        family: '${json['family'] ?? 'IPv4'}',
        readOnly: json['readOnly'] == true,
        nextHops: _listOf(
          json['nextHops'],
          HostNetworkRouteNextHop.fromJson,
        ),
        managed: json['managed'] == true,
        applied: json['applied'] == true,
      );

  final bool editable;
  final String reason;
  final String source;
  final String destination;
  final String gateway;
  final String interface;
  final int metric;
  final String table;
  final String protocol;
  final String scope;
  final String family;
  final bool readOnly;
  final List<HostNetworkRouteNextHop> nextHops;
  final bool managed;
  final bool applied;

  Map<String, dynamic> toJson() => {
    'source': source,
    'destination': destination,
    'gateway': gateway,
    'interface': interface,
    'metric': metric,
    'table': table,
    'protocol': protocol,
    'scope': scope,
    'family': family,
    'nextHops': nextHops.map((e) => e.toJson()).toList(),
  };
}

class HostNetworkOverview {
  const HostNetworkOverview({
    this.persistence = const HostNetworkPersistence(),
    this.interfaces = const [],
    this.routes = const [],
  });

  factory HostNetworkOverview.fromJson(Map<String, dynamic> json) =>
      HostNetworkOverview(
        persistence: json['persistence'] is Map
            ? HostNetworkPersistence.fromJson(
                Map<String, dynamic>.from(json['persistence'] as Map),
              )
            : const HostNetworkPersistence(),
        interfaces: _listOf(
          json['interfaces'],
          HostNetworkInterface.fromJson,
        ),
        routes: _listOf(json['routes'], HostNetworkRoute.fromJson),
      );

  final HostNetworkPersistence persistence;
  final List<HostNetworkInterface> interfaces;
  final List<HostNetworkRoute> routes;
}

class HostNetworkRouteCheck {
  const HostNetworkRouteCheck({
    this.skipped = false,
    this.failed = false,
    this.reachable = false,
    this.message = '',
  });

  factory HostNetworkRouteCheck.fromJson(Map<String, dynamic> json) =>
      HostNetworkRouteCheck(
        skipped: json['skipped'] == true,
        failed: json['failed'] == true,
        reachable: json['reachable'] == true,
        message: '${json['message'] ?? ''}',
      );

  final bool skipped;
  final bool failed;
  final bool reachable;
  final String message;
}

int _intOf(Object? value) => value is num
    ? value.toInt()
    : int.tryParse('$value') ?? 0;

List<String> _stringsOf(Object? value) => value is List
    ? value.map((e) => '$e').toList(growable: false)
    : const [];

List<T> _listOf<T>(Object? value, T Function(Map<String, dynamic>) fromJson) {
  if (value is! List) return const [];
  return value
      .whereType<Map>()
      .map((e) => fromJson(Map<String, dynamic>.from(e)))
      .toList(growable: false);
}
