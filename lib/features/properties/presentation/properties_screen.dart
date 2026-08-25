import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/route_paths.dart';
import '../../../shared/widgets/empty_view.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/loading_view.dart';
import '../application/properties_controller.dart';
import '../application/properties_state.dart';
import '../data/models/property.dart';
import 'widgets/property_list_tile.dart';

/// Property list, rendered inside [AppShell]. Backed by the documented
/// `GET /properties` (page, pageSize, search, status, category, city).
class PropertiesScreen extends ConsumerStatefulWidget {
  const PropertiesScreen({super.key});

  @override
  ConsumerState<PropertiesScreen> createState() => _PropertiesScreenState();
}

class _PropertiesScreenState extends ConsumerState<PropertiesScreen> {
  final _searchController = TextEditingController();
  final _cityController = TextEditingController();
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
    _cityController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      ref.read(propertiesControllerProvider.notifier).loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(propertiesControllerProvider);
    final controller = ref.read(propertiesControllerProvider.notifier);

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                hintText: 'Search properties',
                prefixIcon: Icon(Icons.search),
                isDense: true,
                border: OutlineInputBorder(),
              ),
              onChanged: controller.search,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<PropertyStatus?>(
                    initialValue: state.statusFilter,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Status', isDense: true, border: OutlineInputBorder()),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('Any')),
                      for (final s in PropertyStatus.values) DropdownMenuItem(value: s, child: Text(s.label)),
                    ],
                    onChanged: controller.setStatusFilter,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<PropertyCategory?>(
                    initialValue: state.categoryFilter,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Category', isDense: true, border: OutlineInputBorder()),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('Any')),
                      for (final c in PropertyCategory.values) DropdownMenuItem(value: c, child: Text(c.label)),
                    ],
                    onChanged: controller.setCategoryFilter,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _cityController,
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                hintText: 'Filter by city',
                prefixIcon: Icon(Icons.location_city_outlined),
                isDense: true,
                border: OutlineInputBorder(),
              ),
              onChanged: controller.setCityFilter,
            ),
          ),
          Expanded(child: _buildBody(context, state, controller)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(RoutePaths.createProperty),
        icon: const Icon(Icons.add_home_work_outlined),
        label: const Text('Create Property'),
      ),
    );
  }

  Widget _buildBody(BuildContext context, PropertiesState state, PropertiesController controller) {
    switch (state.status) {
      case PropertiesStatus.loading:
        return const LoadingView();
      case PropertiesStatus.error:
        return ErrorView(message: state.errorMessage ?? 'Something went wrong.', onRetry: controller.refresh);
      case PropertiesStatus.empty:
        return RefreshIndicator(
          onRefresh: controller.refresh,
          child: ListView(
            children: [
              SizedBox(
                height: MediaQuery.sizeOf(context).height * 0.5,
                child: const EmptyView(message: 'No properties match the current search/filters.'),
              ),
            ],
          ),
        );
      case PropertiesStatus.data:
        return RefreshIndicator(
          onRefresh: controller.refresh,
          child: ListView.separated(
            controller: _scrollController,
            itemCount: state.properties.length + (state.hasMore ? 1 : 0),
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              if (index >= state.properties.length) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              final property = state.properties[index];
              return PropertyListTile(
                property: property,
                onTap: () => context.push(RoutePaths.propertyDetail(property.id), extra: property),
              );
            },
          ),
        );
    }
  }
}
