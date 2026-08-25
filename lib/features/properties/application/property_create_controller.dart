import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../data/models/create_property_request.dart';
import '../data/property_repository.dart';
import 'properties_controller.dart';
import 'property_create_state.dart';

/// Owns the create-property submission state (CLAUDE.md Phase 5 sections
/// 9, 18) — mirrors `CustomerCreateController`. On success, refreshes the
/// property list so the new property becomes visible there.
class PropertyCreateController extends Notifier<PropertyCreateState> {
  @override
  PropertyCreateState build() => const PropertyCreateState();

  Future<bool> submit(CreatePropertyRequest request) async {
    state = const PropertyCreateState(status: PropertyCreateStatus.submitting);
    try {
      final repository = ref.read(propertyRepositoryProvider);
      final property = await repository.create(request);
      state = PropertyCreateState(status: PropertyCreateStatus.success, createdProperty: property);
      ref.read(propertiesControllerProvider.notifier).refresh();
      return true;
    } on AppException catch (e) {
      state = PropertyCreateState(status: PropertyCreateStatus.error, errorMessage: e.message);
      return false;
    } catch (_) {
      state = PropertyCreateState(status: PropertyCreateStatus.error, errorMessage: const UnknownException().message);
      return false;
    }
  }
}

final propertyCreateControllerProvider = NotifierProvider<PropertyCreateController, PropertyCreateState>(
  PropertyCreateController.new,
);
