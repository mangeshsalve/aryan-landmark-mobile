import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../data/customer_repository.dart';
import 'customers_state.dart';

/// Owns customer list state: search (debounced), pagination via
/// documented `page`/`pageSize` params, and load/error/empty handling
/// (CLAUDE.md Phase 4 sections 6, 15).
class CustomersController extends Notifier<CustomersState> {
  static const _pageSize = 20;
  static const _searchDebounce = Duration(milliseconds: 400);

  Timer? _debounce;

  @override
  CustomersState build() {
    ref.onDispose(() => _debounce?.cancel());
    Future.microtask(() => _fetch(page: 1));
    return const CustomersState();
  }

  Future<void> refresh() => _fetch(page: 1);

  Future<void> loadMore() async {
    final current = state;
    if (current.status != CustomersStatus.data || !current.hasMore || current.isLoadingMore) return;
    state = CustomersState(
      status: current.status,
      customers: current.customers,
      page: current.page,
      hasMore: current.hasMore,
      isLoadingMore: true,
      searchQuery: current.searchQuery,
    );
    await _fetch(page: current.page + 1, append: true);
  }

  void search(String query) {
    _debounce?.cancel();
    _debounce = Timer(_searchDebounce, () => _fetch(page: 1, searchQuery: query));
  }

  Future<void> _fetch({required int page, bool append = false, String? searchQuery}) async {
    final effectiveSearch = searchQuery ?? state.searchQuery;

    if (!append) {
      state = CustomersState(status: CustomersStatus.loading, searchQuery: effectiveSearch);
    }

    try {
      final repository = ref.read(customerRepositoryProvider);
      final result = await repository.list(page: page, pageSize: _pageSize, search: effectiveSearch);
      final combined = append ? [...state.customers, ...result.customers] : result.customers;

      state = CustomersState(
        status: combined.isEmpty ? CustomersStatus.empty : CustomersStatus.data,
        customers: combined,
        page: page,
        hasMore: result.pagination?.hasNextPage ?? false,
        searchQuery: effectiveSearch,
      );
    } on AppException catch (e) {
      if (append) {
        // Keep the already-loaded list visible; just stop the spinner so
        // the user can retry by scrolling again.
        state = CustomersState(
          status: state.status,
          customers: state.customers,
          page: state.page,
          hasMore: state.hasMore,
          searchQuery: state.searchQuery,
        );
      } else {
        state = CustomersState(status: CustomersStatus.error, errorMessage: e.message, searchQuery: effectiveSearch);
      }
    } catch (_) {
      if (!append) {
        state = CustomersState(
          status: CustomersStatus.error,
          errorMessage: const UnknownException().message,
          searchQuery: effectiveSearch,
        );
      }
    }
  }
}

final customersControllerProvider = NotifierProvider<CustomersController, CustomersState>(CustomersController.new);
