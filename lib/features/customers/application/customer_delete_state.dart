enum CustomerDeleteStatus { idle, deleting, error }

class CustomerDeleteState {
  const CustomerDeleteState({this.status = CustomerDeleteStatus.idle, this.errorMessage});

  final CustomerDeleteStatus status;
  final String? errorMessage;
}
