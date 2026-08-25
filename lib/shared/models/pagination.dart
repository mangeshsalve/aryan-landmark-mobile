/// Mirrors the backend's `Pagination` schema, returned on every paginated
/// list response (docs/backend-api-reference/api-conventions.md). Shared
/// across features rather than duplicated per list screen.
class Pagination {
  const Pagination({required this.page, required this.pageSize, required this.total, required this.totalPages});

  final int page;
  final int pageSize;
  final int total;
  final int totalPages;

  factory Pagination.fromJson(Map<String, dynamic> json) => Pagination(
        page: json['page'] as int,
        pageSize: json['pageSize'] as int,
        total: json['total'] as int,
        totalPages: json['totalPages'] as int,
      );

  bool get hasNextPage => page < totalPages;
}
