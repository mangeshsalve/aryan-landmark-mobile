import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/empty_view.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/loading_view.dart';
import '../../properties/data/models/property.dart';
import '../application/public_properties_controller.dart';
import '../application/public_properties_state.dart';
import 'widgets/public_property_card.dart';

/// Unauthenticated public property browsing — backed by
/// `GET /public/properties` (page, pageSize, category, city). The
/// backend already restricts results to `isPublic=true AND
/// status=AVAILABLE`; this screen does not reproduce that filter
/// (CLAUDE.md Phase 8 section 6). Reachable without logging in — see
/// `app_router.dart`.
class PublicPropertiesScreen extends ConsumerStatefulWidget {
  const PublicPropertiesScreen({super.key});

  @override
  ConsumerState<PublicPropertiesScreen> createState() => _PublicPropertiesScreenState();
}

class _PublicPropertiesScreenState extends ConsumerState<PublicPropertiesScreen> {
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
    _cityController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      ref.read(publicPropertiesControllerProvider.notifier).loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(publicPropertiesControllerProvider);
    final controller = ref.read(publicPropertiesControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Available Properties')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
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
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _cityController,
                    decoration: const InputDecoration(labelText: 'City', isDense: true, border: OutlineInputBorder()),
                    onChanged: controller.setCityFilter,
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: _buildBody(context, state, controller)),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, PublicPropertiesState state, PublicPropertiesController controller) {
    switch (state.status) {
      case PublicPropertiesStatus.loading:
        return const LoadingView();
      case PublicPropertiesStatus.error:
        return ErrorView(message: state.errorMessage ?? 'Something went wrong.', onRetry: controller.refresh);
      case PublicPropertiesStatus.empty:
        return RefreshIndicator(
          onRefresh: controller.refresh,
          child: ListView(
            children: [
              SizedBox(
                height: MediaQuery.sizeOf(context).height * 0.5,
                child: const EmptyView(message: 'No properties match the current search.'),
              ),
            ],
          ),
        );
      case PublicPropertiesStatus.data:
        return RefreshIndicator(
          onRefresh: controller.refresh,
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: state.properties.length + (state.hasMore ? 1 : 0),
            itemBuilder: (context, index) {
              if (index >= state.properties.length) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              return PublicPropertyCard(property: state.properties[index]);
            },
          ),
        );
    }
  }
}
