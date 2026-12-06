
class PaginationDto {
  const PaginationDto({
    this.page = 1,
    this.limit = 20,
    this.total = 0,
    this.totalPages = 0,
  });

  final int page;
  final int limit;
  final int total;
  final int totalPages;

  bool get hasNextPage => page < totalPages;

  bool get hasPreviousPage => page > 1;

  factory PaginationDto.fromJson(Map<String, dynamic> json) {
    return PaginationDto(
      page: _toInt(json['page']) ?? 1,
      limit: _toInt(json['limit']) ?? 20,
      total: _toInt(json['total']) ?? 0,
      totalPages: _toInt(json['total_pages']) ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'page': page,
      'limit': limit,
      'total': total,
      'total_pages': totalPages,
    };
  }

  PaginationDto nextPage() {
    if (!hasNextPage) return this;

    return PaginationDto(
      page: page + 1,
      limit: limit,
      total: total,
      totalPages: totalPages,
    );
  }

  PaginationDto previousPage() {
    if (!hasPreviousPage) return this;

    return PaginationDto(
      page: page - 1,
      limit: limit,
      total: total,
      totalPages: totalPages,
    );
  }

  static int? _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }
}
