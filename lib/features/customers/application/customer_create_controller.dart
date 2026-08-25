import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../data/customer_repository.dart';
import '../data/models/create_customer_request.dart';
import 'customer_create_state.dart';
import 'customers_controller.dart';

/// Owns the create-customer submission state (CLAUDE.md Phase 4
/// continuation sections 5, 11). On success, the newly created customer is
/// the authoritative master record returned by the backend, and the
/// customer list is refreshed so it becomes visible there.
class CustomerCreateController extends Notifier<CustomerCreateState> {
  @override
  CustomerCreateState build() => const CustomerCreateState();

  Future<bool> submit(CreateCustomerRequest request) async {
    state = const CustomerCreateState(status: CustomerCreateStatus.submitting);
    try {
      final repository = ref.read(customerRepositoryProvider);
      final customer = await repository.create(request);
      state = CustomerCreateState(status: CustomerCreateStatus.success, createdCustomer: customer);
      ref.read(customersControllerProvider.notifier).refresh();
      return true;
    } on AppException catch (e) {
      state = CustomerCreateState(status: CustomerCreateStatus.error, errorMessage: e.message);
      return false;
    } catch (_) {
      state = CustomerCreateState(status: CustomerCreateStatus.error, errorMessage: const UnknownException().message);
      return false;
    }
  }
}

final customerCreateControllerProvider = NotifierProvider<CustomerCreateController, CustomerCreateState>(
  CustomerCreateController.new,
);
