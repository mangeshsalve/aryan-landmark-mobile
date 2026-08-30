enum PropertyDeleteStatus { idle, deleting, error }

class PropertyDeleteState {
  const PropertyDeleteState({this.status = PropertyDeleteStatus.idle, this.errorMessage});

  final PropertyDeleteStatus status;
  final String? errorMessage;
}
