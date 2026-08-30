import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/route_paths.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/loading_view.dart';
import '../../../shared/widgets/labeled_value.dart';
import '../../auth/application/auth_controller.dart';
import '../application/customer_delete_controller.dart';
import '../application/customer_delete_state.dart';
import '../application/customer_detail_controller.dart';
import '../application/customer_detail_state.dart';
import '../data/models/customer.dart';

/// Fetches the customer via `GET /customers/{id}` using the route's
/// [customerId] — the authoritative source. [initialCustomer], when passed
/// via `extra` from the list, is only an optimistic preview shown while
/// the real fetch is in flight; it's replaced by the backend response as
/// soon as it arrives, and never used in its place.
class CustomerDetailScreen extends ConsumerStatefulWidget {
  const CustomerDetailScreen({super.key, required this.customerId, this.initialCustomer});

  final String customerId;
  final Customer? initialCustomer;

  @override
  ConsumerState<CustomerDetailScreen> createState() => _CustomerDetailScreenState();
}

class _CustomerDetailScreenState extends ConsumerState<CustomerDetailScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(customerDetailControllerProvider.notifier).load(widget.customerId));
  }

  Future<void> _delete(Customer customer) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Customer?'),
        content: Text('Delete "${customer.name}"? This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final success = await ref.read(customerDeleteControllerProvider.notifier).delete(customer.id);
    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Customer deleted')));
      context.go(RoutePaths.customers);
    } else {
      final message = ref.read(customerDeleteControllerProvider).errorMessage ?? 'Could not delete this customer.';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(customerDetailControllerProvider);
    final displayCustomer = state.customer ?? widget.initialCustomer;
    final isAdmin = ref.watch(authControllerProvider).user?.isAdmin ?? false;
    final deleteState = ref.watch(customerDeleteControllerProvider);
    final isDeleting = deleteState.status == CustomerDeleteStatus.deleting;

    return Scaffold(
      appBar: AppBar(
        title: Text(displayCustomer?.name ?? 'Customer'),
        actions: [
          if (displayCustomer != null && isAdmin)
            isDeleting
                ? const Padding(
                    padding: EdgeInsets.all(16),
                    child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.5)),
                  )
                : IconButton(
                    icon: Icon(Icons.delete_outline, color: Theme.of(context).colorScheme.error),
                    tooltip: 'Delete',
                    onPressed: () => _delete(displayCustomer),
                  ),
        ],
      ),
      body: SafeArea(child: _buildBody(context, state, displayCustomer)),
    );
  }

  Widget _buildBody(BuildContext context, CustomerDetailState state, Customer? displayCustomer) {
    if (state.status == CustomerDetailStatus.notFound) {
      return const ErrorView(message: 'This customer no longer exists or could not be found.');
    }

    if (state.status == CustomerDetailStatus.error && displayCustomer == null) {
      return ErrorView(
        message: state.errorMessage ?? 'Something went wrong.',
        onRetry: () => ref.read(customerDetailControllerProvider.notifier).load(widget.customerId),
      );
    }

    if (displayCustomer == null) {
      return const LoadingView();
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LabeledValue(label: 'Name', value: displayCustomer.name),
            LabeledValue(label: 'Mobile', value: displayCustomer.mobile ?? '—'),
            LabeledValue(label: 'Alternate Mobile', value: displayCustomer.alternateMobile ?? '—'),
            LabeledValue(label: 'Email', value: displayCustomer.email ?? '—'),
            LabeledValue(label: 'Address', value: displayCustomer.address ?? '—'),
            LabeledValue(label: 'City', value: displayCustomer.city ?? '—'),
            LabeledValue(label: 'State', value: displayCustomer.state ?? '—'),
            LabeledValue(label: 'Pincode', value: displayCustomer.pincode ?? '—'),
            LabeledValue(label: 'Status', value: displayCustomer.status?.label ?? 'Unknown'),
            if (displayCustomer.createdAt != null)
              LabeledValue(label: 'Customer since', value: _formatDate(displayCustomer.createdAt!)),
          ],
        ),
      ),
    );
  }

  static String _formatDate(DateTime dt) {
    final local = dt.toLocal();
    return '${local.year.toString().padLeft(4, '0')}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')}';
  }
}
