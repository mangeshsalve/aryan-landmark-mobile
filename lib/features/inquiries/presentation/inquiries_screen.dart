import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/route_paths.dart';
import '../../../shared/widgets/empty_view.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/loading_view.dart';
import '../application/inquiries_controller.dart';
import '../application/inquiries_state.dart';
import '../data/models/inquiry.dart';
import 'widgets/inquiry_list_tile.dart';

/// Inquiry list, rendered inside [AppShell]. Backed by the documented
/// `GET /inquiries` (page, pageSize, status, priority — no `search`
/// parameter is documented, so none is implemented).
class InquiriesScreen extends ConsumerStatefulWidget {
  const InquiriesScreen({super.key});

  @override
  ConsumerState<InquiriesScreen> createState() => _InquiriesScreenState();
}

class _InquiriesScreenState extends ConsumerState<InquiriesScreen> {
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
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      ref.read(inquiriesControllerProvider.notifier).loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(inquiriesControllerProvider);
    final controller = ref.read(inquiriesControllerProvider.notifier);

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: FilterChip(
              label: const Text('Assigned to me'),
              selected: state.assignedToMe,
              onSelected: controller.setAssignedToMe,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<InquiryStatus?>(
                    initialValue: state.statusFilter,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Status', isDense: true, border: OutlineInputBorder()),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('Any')),
                      for (final s in InquiryStatus.values) DropdownMenuItem(value: s, child: Text(s.label)),
                    ],
                    onChanged: controller.setStatusFilter,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<InquiryPriority?>(
                    initialValue: state.priorityFilter,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Priority', isDense: true, border: OutlineInputBorder()),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('Any')),
                      for (final p in InquiryPriority.values) DropdownMenuItem(value: p, child: Text(p.label)),
                    ],
                    onChanged: controller.setPriorityFilter,
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: _buildBody(context, state, controller)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(RoutePaths.createInquiry),
        icon: const Icon(Icons.add_comment_outlined),
        label: const Text('Create Inquiry'),
      ),
    );
  }

  Widget _buildBody(BuildContext context, InquiriesState state, InquiriesController controller) {
    switch (state.status) {
      case InquiriesStatus.loading:
        return const LoadingView();
      case InquiriesStatus.error:
        return ErrorView(message: state.errorMessage ?? 'Something went wrong.', onRetry: controller.refresh);
      case InquiriesStatus.empty:
        return RefreshIndicator(
          onRefresh: controller.refresh,
          child: ListView(
            children: [
              SizedBox(
                height: MediaQuery.sizeOf(context).height * 0.5,
                child: const EmptyView(message: 'No inquiries match the current filters.'),
              ),
            ],
          ),
        );
      case InquiriesStatus.data:
        return RefreshIndicator(
          onRefresh: controller.refresh,
          child: ListView.separated(
            controller: _scrollController,
            itemCount: state.inquiries.length + (state.hasMore ? 1 : 0),
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              if (index >= state.inquiries.length) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              final inquiry = state.inquiries[index];
              return InquiryListTile(
                inquiry: inquiry,
                onTap: () => context.push(RoutePaths.inquiryDetail(inquiry.id), extra: inquiry),
              );
            },
          ),
        );
    }
  }
}
