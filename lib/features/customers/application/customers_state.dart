import '../data/models/customer.dart';

enum CustomersStatus { loading, data, empty, error }

class CustomersState {
  const CustomersState({
    this.status = CustomersStatus.loading,
    this.customers = const [],
    this.page = 1,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.searchQuery = '',
    this.errorMessage,
  });

  final CustomersStatus status;
  final List<Customer> customers;
  final int page;
  final bool hasMore;
  final bool isLoadingMore;
  final String searchQuery;
  final String? errorMessage;
}
