import '../data/models/property.dart';

enum PropertiesStatus { loading, data, empty, error }

class PropertiesState {
  const PropertiesState({
    this.status = PropertiesStatus.loading,
    this.properties = const [],
    this.page = 1,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.searchQuery = '',
    this.statusFilter,
    this.categoryFilter,
    this.cityFilter = '',
    this.errorMessage,
  });

  final PropertiesStatus status;
  final List<Property> properties;
  final int page;
  final bool hasMore;
  final bool isLoadingMore;
  final String searchQuery;
  final PropertyStatus? statusFilter;
  final PropertyCategory? categoryFilter;
  final String cityFilter;
  final String? errorMessage;
}
