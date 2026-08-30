import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../data/property_repository.dart';
import 'properties_controller.dart';
import 'property_delete_state.dart';

/// Owns `DELETE /properties/{id}` (CLAUDE.md Phase 18B Part 7). ADMIN-only
/// server-side; never blocked by linked inquiries (they lose the property
/// link server-side — Flutter does not touch inquiry data). On success,
/// refreshes the property list.
class PropertyDeleteController extends Notifier<PropertyDeleteState> {
  @override
  PropertyDeleteState build() => const PropertyDeleteState();

  Future<bool> delete(String propertyId) async {
    if (state.status == PropertyDeleteStatus.deleting) return false;
    state = const PropertyDeleteState(status: PropertyDeleteStatus.deleting);
    try {
      await ref.read(propertyRepositoryProvider).delete(propertyId);
      state = const PropertyDeleteState();
      ref.read(propertiesControllerProvider.notifier).refresh();
      return true;
    } on AppException catch (e) {
      state = PropertyDeleteState(status: PropertyDeleteStatus.error, errorMessage: e.message);
      return false;
    } catch (_) {
      state = PropertyDeleteState(status: PropertyDeleteStatus.error, errorMessage: const UnknownException().message);
      return false;
    }
  }
}

final propertyDeleteControllerProvider = NotifierProvider<PropertyDeleteController, PropertyDeleteState>(
  PropertyDeleteController.new,
);
