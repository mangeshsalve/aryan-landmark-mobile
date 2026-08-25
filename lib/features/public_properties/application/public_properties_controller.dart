import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../properties/data/models/property.dart';
import '../data/public_property_repository.dart';
import 'public_properties_state.dart';

/// Owns public property list state — mirrors `PropertiesController`'s
/// pattern. Only `category`/`city` filters exist because that's all
/// `GET /public/properties` documents; no `search`, no `status` (the
/// backend already fixes `status=AVAILABLE` server-side).
class PublicPropertiesController extends Notifier<PublicPropertiesState> {
  static const _pageSize = 20;
  static const _debounceDuration = Duration(milliseconds: 400);

  Timer? _debounce;

  @override
  PublicPropertiesState build() {
    ref.onDispose(() => _debounce?.cancel());
    Future.microtask(() => _fetch(page: 1));
    return const PublicPropertiesState();
  }

  Future<void> refresh() => _fetch(page: 1);

  Future<void> loadMore() async {
    final current = state;
    if (current.status != PublicPropertiesStatus.data || !current.hasMore || current.isLoadingMore) return;
    state = PublicPropertiesState(
      status: current.status,
      properties: current.properties,
      page: current.page,
      hasMore: current.hasMore,
      isLoadingMore: true,
      categoryFilter: current.categoryFilter,
      cityFilter: current.cityFilter,
    );
    await _fetch(page: current.page + 1, append: true);
  }

  void setCategoryFilter(PropertyCategory? category) =>
      _fetch(page: 1, categoryFilter: category, clearCategoryFilter: category == null);

  void setCityFilter(String city) {
    _debounce?.cancel();
    _debounce = Timer(_debounceDuration, () => _fetch(page: 1, cityFilter: city));
  }

  Future<void> _fetch({
    required int page,
    bool append = false,
    String? cityFilter,
    PropertyCategory? categoryFilter,
    bool clearCategoryFilter = false,
  }) async {
    final effectiveCity = cityFilter ?? state.cityFilter;
    final effectiveCategory = clearCategoryFilter ? null : (categoryFilter ?? state.categoryFilter);

    if (!append) {
      state = PublicPropertiesState(
        status: PublicPropertiesStatus.loading,
        cityFilter: effectiveCity,
        categoryFilter: effectiveCategory,
      );
    }

    try {
      final repository = ref.read(publicPropertyRepositoryProvider);
      final result = await repository.list(page: page, pageSize: _pageSize, category: effectiveCategory, city: effectiveCity);
      final combined = append ? [...state.properties, ...result.properties] : result.properties;

      state = PublicPropertiesState(
        status: combined.isEmpty ? PublicPropertiesStatus.empty : PublicPropertiesStatus.data,
        properties: combined,
        page: page,
        hasMore: result.pagination?.hasNextPage ?? false,
        cityFilter: effectiveCity,
        categoryFilter: effectiveCategory,
      );
    } on AppException catch (e) {
      if (append) {
        state = PublicPropertiesState(
          status: state.status,
          properties: state.properties,
          page: state.page,
          hasMore: state.hasMore,
          cityFilter: state.cityFilter,
          categoryFilter: state.categoryFilter,
        );
      } else {
        state = PublicPropertiesState(
          status: PublicPropertiesStatus.error,
          errorMessage: e.message,
          cityFilter: effectiveCity,
          categoryFilter: effectiveCategory,
        );
      }
    } catch (_) {
      if (!append) {
        state = PublicPropertiesState(
          status: PublicPropertiesStatus.error,
          errorMessage: const UnknownException().message,
          cityFilter: effectiveCity,
          categoryFilter: effectiveCategory,
        );
      }
    }
  }
}

final publicPropertiesControllerProvider = NotifierProvider<PublicPropertiesController, PublicPropertiesState>(
  PublicPropertiesController.new,
);
