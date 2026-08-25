import '../data/models/customer.dart';

enum CustomerDetailStatus { loading, success, notFound, error }

class CustomerDetailState {
  const CustomerDetailState({this.status = CustomerDetailStatus.loading, this.customer, this.errorMessage});

  final CustomerDetailStatus status;
  final Customer? customer;
  final String? errorMessage;
}
