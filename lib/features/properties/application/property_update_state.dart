enum PropertyUpdateStatus { idle, submitting, success, error }

class PropertyUpdateState {
  const PropertyUpdateState({this.status = PropertyUpdateStatus.idle, this.errorMessage});

  final PropertyUpdateStatus status;
  final String? errorMessage;
}
