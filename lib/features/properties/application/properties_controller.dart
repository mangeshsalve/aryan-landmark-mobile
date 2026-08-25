import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../data/models/property.dart';
import '../data/property_repository.dart';
import 'properties_state.dart';

/// Owns property list state: search + status/category/city filters
/// (debounced where free-text), pagination via documented `page`/
/// `pageSize`, and load/error/empty handling (CLAUDE.md Phase 5 sections
/// 5, 6, 17) — mirrors `CustomersController`'s pattern.
class PropertiesController extends Notifier<PropertiesState> {
  static const _pageSize = 20;
  static const _debounceDuration = Duration(milliseconds: 400);

  Timer? _debounce;

  @override
  PropertiesState build() {
    ref.onDispose(() => _debounce?.cancel());
    Future.microtask(() => _fetch(page: 1));
    return const PropertiesState();
  }

  Future<void> refresh() => _fetch(page: 1);

  Future<void> loadMore() async {
    final current = state;
    if (current.status != PropertiesStatus.data || !current.hasMore || current.isLoadingMore) return;
    state = PropertiesState(
      status: current.status,
      properties: current.properties,
      page: current.page,
      hasMore: current.hasMore,
      isLoadingMore: true,
      searchQuery: current.searchQuery,
      statusFilter: current.statusFilter,
      categoryFilter: current.categoryFilter,
      cityFilter: current.cityFilter,
    );
    await _fetch(page: current.page + 1, append: true);
  }

  void search(String query) {
    _debounce?.cancel();
    _debounce = Timer(_debounceDuration, () => _fetch(page: 1, searchQuery: query));
  }

  void setCityFilter(String city) {
    _debounce?.cancel();
    _debounce = Timer(_debounceDuration, () => _fetch(page: 1, cityFilter: city));
  }

  void setStatusFilter(PropertyStatus? status) {
    _debounce?.cancel();
    _fetch(page: 1, statusFilter: status, clearStatusFilter: status == null);
  }

  void setCategoryFilter(PropertyCategory? category) {
    _debounce?.cancel();
    _fetch(page: 1, categoryFilter: category, clearCategoryFilter: category == null);
  }

  Future<void> _fetch({
    required int page,
    bool append = false,
    String? searchQuery,
    String? cityFilter,
    PropertyStatus? statusFilter,
    bool clearStatusFilter = false,
    PropertyCategory? categoryFilter,
    bool clearCategoryFilter = false,
  }) async {
    final effectiveSearch = searchQuery ?? state.searchQuery;
    final effectiveCity = cityFilter ?? state.cityFilter;
    final effectiveStatus = clearStatusFilter ? null : (statusFilter ?? state.statusFilter);
    final effectiveCategory = clearCategoryFilter ? null : (categoryFilter ?? state.categoryFilter);

    if (!append) {
      state = PropertiesState(
        status: PropertiesStatus.loading,
        searchQuery: effectiveSearch,
        cityFilter: effectiveCity,
        statusFilter: effectiveStatus,
        categoryFilter: effectiveCategory,
      );
    }

    try {
      final repository = ref.read(propertyRepositoryProvider);
      final result = await repository.list(
        page: page,
        pageSize: _pageSize,
        search: effectiveSearch,
        status: effectiveStatus,
        category: effectiveCategory,
        city: effectiveCity,
      );
      final combined = append ? [...state.properties, ...result.properties] : result.properties;

      state = PropertiesState(
        status: combined.isEmpty ? PropertiesStatus.empty : PropertiesStatus.data,
        properties: combined,
        page: page,
        hasMore: result.pagination?.hasNextPage ?? false,
        searchQuery: effectiveSearch,
        cityFilter: effectiveCity,
        statusFilter: effectiveStatus,
        categoryFilter: effectiveCategory,
      );
    } on AppException catch (e) {
      if (append) {
        state = PropertiesState(
          status: state.status,
          properties: state.properties,
          page: state.page,
          hasMore: state.hasMore,
          searchQuery: state.searchQuery,
          cityFilter: state.cityFilter,
          statusFilter: state.statusFilter,
          categoryFilter: state.categoryFilter,
        );
      } else {
        state = PropertiesState(
          status: PropertiesStatus.error,
          errorMessage: e.message,
          searchQuery: effectiveSearch,
          cityFilter: effectiveCity,
          statusFilter: effectiveStatus,
          categoryFilter: effectiveCategory,
        );
      }
    } catch (_) {
      if (!append) {
        state = PropertiesState(
          status: PropertiesStatus.error,
          errorMessage: const UnknownException().message,
          searchQuery: effectiveSearch,
          cityFilter: effectiveCity,
          statusFilter: effectiveStatus,
          categoryFilter: effectiveCategory,
        );
      }
    }
  }
}

final propertiesControllerProvider = NotifierProvider<PropertiesController, PropertiesState>(PropertiesController.new);
