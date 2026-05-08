class PagedResponse<T> {
  final List<T> data;
  final int page;
  final int limit;
  final int total;
  final int pages;

  PagedResponse({
    required this.data,
    required this.page,
    required this.limit,
    required this.total,
    required this.pages,
  });

  factory PagedResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) itemFromJson,
  ) {
    final rawData = json['data'];
    final list = rawData is List ? rawData : const [];
    final items = list
        .whereType<Map>()
        .map((e) => itemFromJson(Map<String, dynamic>.from(e)))
        .toList();

    int parseInt(dynamic value, int fallback) {
      if (value is int) return value;
      return int.tryParse(value?.toString() ?? '') ?? fallback;
    }

    return PagedResponse(
      data: items,
      page: parseInt(json['page'], 1),
      limit: parseInt(json['limit'], 20),
      total: parseInt(json['total'], items.length),
      pages: parseInt(json['pages'], 1),
    );
  }
}

