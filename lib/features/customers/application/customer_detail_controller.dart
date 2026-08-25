import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../data/customer_repository.dart';
import 'customer_detail_state.dart';

/// Fetches a single customer via `GET /customers/{id}` — the route id is
/// authoritative; any `extra` passed from the list is only an optional
/// optimistic preview while this load is in flight (CLAUDE.md Phase 4
/// continuation section 3).
class CustomerDetailController extends Notifier<CustomerDetailState> {
  @override
  CustomerDetailState build() => const CustomerDetailState();

  Future<void> load(String customerId) async {
    state = const CustomerDetailState(status: CustomerDetailStatus.loading);
    try {
      final repository = ref.read(customerRepositoryProvider);
      final customer = await repository.getById(customerId);
      state = CustomerDetailState(status: CustomerDetailStatus.success, customer: customer);
    } on NotFoundException catch (e) {
      state = CustomerDetailState(status: CustomerDetailStatus.notFound, errorMessage: e.message);
    } on AppException catch (e) {
      state = CustomerDetailState(status: CustomerDetailStatus.error, errorMessage: e.message);
    } catch (_) {
      state = CustomerDetailState(status: CustomerDetailStatus.error, errorMessage: const UnknownException().message);
    }
  }
}

final customerDetailControllerProvider = NotifierProvider<CustomerDetailController, CustomerDetailState>(
  CustomerDetailController.new,
);
