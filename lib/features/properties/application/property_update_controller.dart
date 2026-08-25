import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../data/models/update_property_request.dart';
import '../data/property_repository.dart';
import 'properties_controller.dart';
import 'property_detail_controller.dart';
import 'property_update_state.dart';

/// Owns the update-property submission state (CLAUDE.md Phase 5 section
/// 10). On success, refreshes both the shared detail state (so the detail
/// screen reflects the change immediately on pop) and the list.
class PropertyUpdateController extends Notifier<PropertyUpdateState> {
  @override
  PropertyUpdateState build() => const PropertyUpdateState();

  Future<bool> submit(String propertyId, UpdatePropertyRequest request) async {
    state = const PropertyUpdateState(status: PropertyUpdateStatus.submitting);
    try {
      final repository = ref.read(propertyRepositoryProvider);
      await repository.update(propertyId, request);
      state = const PropertyUpdateState(status: PropertyUpdateStatus.success);
      await ref.read(propertyDetailControllerProvider.notifier).load(propertyId);
      ref.read(propertiesControllerProvider.notifier).refresh();
      return true;
    } on AppException catch (e) {
      state = PropertyUpdateState(status: PropertyUpdateStatus.error, errorMessage: e.message);
      return false;
    } catch (_) {
      state = PropertyUpdateState(status: PropertyUpdateStatus.error, errorMessage: const UnknownException().message);
      return false;
    }
  }
}

final propertyUpdateControllerProvider = NotifierProvider<PropertyUpdateController, PropertyUpdateState>(
  PropertyUpdateController.new,
);
