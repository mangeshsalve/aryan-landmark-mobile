import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/route_paths.dart';
import '../../../shared/widgets/empty_view.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/loading_view.dart';
import '../application/customers_controller.dart';
import '../application/customers_state.dart';
import 'widgets/customer_list_tile.dart';

/// Customer list, rendered inside [AppShell]. Backed by the documented
/// `GET /customers` (page, pageSize, search). Create Customer is available
/// to both ADMIN and EMPLOYEE, per `POST /customers` (applicationBearer).
class CustomersScreen extends ConsumerStatefulWidget {
  const CustomersScreen({super.key});

  @override
  ConsumerState<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends ConsumerState<CustomersScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      ref.read(customersControllerProvider.notifier).loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(customersControllerProvider);
    final controller = ref.read(customersControllerProvider.notifier);

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                hintText: 'Search customers',
                prefixIcon: Icon(Icons.search),
                isDense: true,
                border: OutlineInputBorder(),
              ),
              onChanged: controller.search,
            ),
          ),
          Expanded(child: _buildBody(context, state, controller)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(RoutePaths.createCustomer),
        icon: const Icon(Icons.person_add_alt),
        label: const Text('Create Customer'),
      ),
    );
  }

  Widget _buildBody(BuildContext context, CustomersState state, CustomersController controller) {
    switch (state.status) {
      case CustomersStatus.loading:
        return const LoadingView();
      case CustomersStatus.error:
        return ErrorView(message: state.errorMessage ?? 'Something went wrong.', onRetry: controller.refresh);
      case CustomersStatus.empty:
        return RefreshIndicator(
          onRefresh: controller.refresh,
          child: ListView(
            children: [
              SizedBox(
                height: MediaQuery.sizeOf(context).height * 0.6,
                child: EmptyView(
                  message: state.searchQuery.isEmpty
                      ? 'No customers yet.'
                      : 'No customers match "${state.searchQuery}".',
                ),
              ),
            ],
          ),
        );
      case CustomersStatus.data:
        return RefreshIndicator(
          onRefresh: controller.refresh,
          child: ListView.separated(
            controller: _scrollController,
            itemCount: state.customers.length + (state.hasMore ? 1 : 0),
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              if (index >= state.customers.length) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              final customer = state.customers[index];
              return CustomerListTile(
                customer: customer,
                onTap: () => context.push(RoutePaths.customerDetail(customer.id), extra: customer),
              );
            },
          ),
        );
    }
  }
}
