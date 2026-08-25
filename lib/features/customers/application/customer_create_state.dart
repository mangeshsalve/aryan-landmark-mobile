import '../data/models/customer.dart';

enum CustomerCreateStatus { idle, submitting, success, error }

class CustomerCreateState {
  const CustomerCreateState({this.status = CustomerCreateStatus.idle, this.errorMessage, this.createdCustomer});

  final CustomerCreateStatus status;
  final String? errorMessage;
  final Customer? createdCustomer;
}
