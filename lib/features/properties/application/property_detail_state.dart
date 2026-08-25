import '../data/models/property.dart';

enum PropertyDetailStatus { loading, success, notFound, error }

class PropertyDetailState {
  const PropertyDetailState({this.status = PropertyDetailStatus.loading, this.property, this.errorMessage});

  final PropertyDetailStatus status;
  final Property? property;
  final String? errorMessage;
}
