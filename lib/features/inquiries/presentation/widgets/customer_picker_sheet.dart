import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/route_paths.dart';
import '../../../../shared/widgets/empty_view.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../customers/data/customer_repository.dart';
import '../../../customers/data/models/customer.dart';

/// Reuses the existing `customerRepositoryProvider` — no duplicate
/// Customer model or repository (CLAUDE.md Phase 6 sections 7, 29).
/// Returns the selected [Customer] via `Navigator.pop`.
///
/// "+ Add Customer" (Phase 13) pushes the existing standalone
/// `/customers/create` route — no second creation form — and if it
/// returns a newly-created [Customer], that becomes this picker's
/// result too, so the caller (Create/Edit Inquiry) selects it
/// automatically without the user having to search for it.
Future<Customer?> showCustomerPickerSheet(BuildContext context) {
  return showModalBottomSheet<Customer>(
    context: context,
    isScrollControlled: true,
    builder: (context) => const _CustomerPickerSheet(),
  );
}

class _CustomerPickerSheet extends ConsumerStatefulWidget {
  const _CustomerPickerSheet();

  @override
  ConsumerState<_CustomerPickerSheet> createState() => _CustomerPickerSheetState();
}

class _CustomerPickerSheetState extends ConsumerState<_CustomerPickerSheet> {
  Timer? _debounce;
  List<Customer>? _results;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _search('');
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () => _search(value));
  }

  Future<void> _addCustomer() async {
    final created = await context.push<Customer>(RoutePaths.createCustomer);
    if (created != null && mounted) Navigator.of(context).pop(created);
  }

  Future<void> _search(String query) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final repository = ref.read(customerRepositoryProvider);
      final result = await repository.list(page: 1, search: query);
      if (!mounted) return;
      setState(() {
        _results = result.customers;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not load customers.';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      expand: false,
      builder: (context, scrollController) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text('Select Customer', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _addCustomer,
                icon: const Icon(Icons.add),
                label: const Text('Add Customer'),
              ),
              const SizedBox(height: 12),
              TextField(
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Search customers',
                  prefixIcon: Icon(Icons.search),
                  isDense: true,
                  border: OutlineInputBorder(),
                ),
                onChanged: _onQueryChanged,
              ),
              const SizedBox(height: 12),
              Expanded(child: _buildBody(scrollController)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody(ScrollController scrollController) {
    if (_loading) return const LoadingView();
    if (_error != null) return ErrorView(message: _error!, onRetry: () => _search(''));
    final results = _results ?? const [];
    if (results.isEmpty) return const EmptyView(message: 'No customers found.');
    return ListView.separated(
      controller: scrollController,
      itemCount: results.length,
      separatorBuilder: (context, index) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final customer = results[index];
        return ListTile(
          title: Text(customer.name),
          subtitle: Text(customer.mobile ?? customer.email ?? 'No contact info'),
          onTap: () => Navigator.of(context).pop(customer),
        );
      },
    );
  }
}
