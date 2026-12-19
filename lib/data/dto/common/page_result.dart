class PageResult<T> {
  const PageResult({required this.total, required this.items});

  final int total;
  final List<T> items;

  factory PageResult.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic> json) fromJsonT,
  ) {
    final itemsJson = json['items'] as List?;
    return PageResult<T>(
      total: (json['total'] as num?)?.toInt() ?? 0,
      items:
          itemsJson?.map((e) {
            if (e is Map<String, dynamic>) return fromJsonT(e);
            if (e is Map) return fromJsonT(Map<String, dynamic>.from(e));
            throw const FormatException('Page items must be JSON objects.');
          }).toList() ??
          <T>[],
    );
  }
}
