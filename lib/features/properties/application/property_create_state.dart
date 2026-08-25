import '../data/models/property.dart';

enum PropertyCreateStatus { idle, submitting, success, error }

class PropertyCreateState {
  const PropertyCreateState({this.status = PropertyCreateStatus.idle, this.errorMessage, this.createdProperty});

  final PropertyCreateStatus status;
  final String? errorMessage;
  final Property? createdProperty;
}
