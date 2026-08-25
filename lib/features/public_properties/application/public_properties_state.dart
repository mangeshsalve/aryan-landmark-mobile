import '../../properties/data/models/property.dart';

enum PublicPropertiesStatus { loading, data, empty, error }

class PublicPropertiesState {
  const PublicPropertiesState({
    this.status = PublicPropertiesStatus.loading,
    this.properties = const [],
    this.page = 1,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.categoryFilter,
    this.cityFilter = '',
    this.errorMessage,
  });

  final PublicPropertiesStatus status;
  final List<Property> properties;
  final int page;
  final bool hasMore;
  final bool isLoadingMore;
  final PropertyCategory? categoryFilter;
  final String cityFilter;
  final String? errorMessage;
}
