import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../data/property_repository.dart';
import 'property_detail_state.dart';

/// Fetches a single property via `GET /properties/{propertyId}` — the
/// route id is authoritative; any `extra` passed from the list is only an
/// optional optimistic preview while this load is in flight (mirrors
/// `CustomerDetailController`, CLAUDE.md Phase 5 section 8).
class PropertyDetailController extends Notifier<PropertyDetailState> {
  @override
  PropertyDetailState build() => const PropertyDetailState();

  Future<void> load(String propertyId) async {
    state = const PropertyDetailState(status: PropertyDetailStatus.loading);
    try {
      final repository = ref.read(propertyRepositoryProvider);
      final property = await repository.getById(propertyId);
      state = PropertyDetailState(status: PropertyDetailStatus.success, property: property);
    } on NotFoundException catch (e) {
      state = PropertyDetailState(status: PropertyDetailStatus.notFound, errorMessage: e.message);
    } on AppException catch (e) {
      state = PropertyDetailState(status: PropertyDetailStatus.error, errorMessage: e.message);
    } catch (_) {
      state = PropertyDetailState(status: PropertyDetailStatus.error, errorMessage: const UnknownException().message);
    }
  }
}

final propertyDetailControllerProvider = NotifierProvider<PropertyDetailController, PropertyDetailState>(
  PropertyDetailController.new,
);
