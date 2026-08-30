import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../data/customer_repository.dart';
import 'customer_delete_state.dart';
import 'customers_controller.dart';

/// Owns `DELETE /customers/{id}` (CLAUDE.md Phase 18B Part 6). ADMIN-only
/// server-side. The endpoint's *only* documented 409 cause (openapi.yaml)
/// is that one or more inquiries still reference this customer, so that
/// exact, precise explanation is shown for any 409 here — clearer than
/// whatever raw message the backend happens to send, and not a guess: it
/// is the one business meaning this status code can have on this
/// endpoint. On success, refreshes the customer list.
class CustomerDeleteController extends Notifier<CustomerDeleteState> {
  @override
  CustomerDeleteState build() => const CustomerDeleteState();

  Future<bool> delete(String customerId) async {
    if (state.status == CustomerDeleteStatus.deleting) return false;
    state = const CustomerDeleteState(status: CustomerDeleteStatus.deleting);
    try {
      await ref.read(customerRepositoryProvider).delete(customerId);
      state = const CustomerDeleteState();
      ref.read(customersControllerProvider.notifier).refresh();
      return true;
    } on AppException catch (e) {
      final message = (e is ApiException && e.statusCode == 409)
          ? 'This customer cannot be deleted because it is still linked to one or more inquiries.'
          : e.message;
      state = CustomerDeleteState(status: CustomerDeleteStatus.error, errorMessage: message);
      return false;
    } catch (_) {
      state = CustomerDeleteState(status: CustomerDeleteStatus.error, errorMessage: const UnknownException().message);
      return false;
    }
  }
}

final customerDeleteControllerProvider = NotifierProvider<CustomerDeleteController, CustomerDeleteState>(
  CustomerDeleteController.new,
);
