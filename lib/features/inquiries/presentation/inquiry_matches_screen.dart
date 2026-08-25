import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/route_paths.dart';
import '../../../shared/widgets/empty_view.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/loading_view.dart';
import '../application/inquiry_matches_controller.dart';
import '../application/inquiry_matches_state.dart';
import '../data/models/inquiry_match.dart';

/// Fetches `GET /inquiries/{inquiryId}/matches` using the route's
/// [inquiryId] — the only authoritative source (CLAUDE.md Phase 12 Part
/// 13: no match list is ever passed via route `extra`). SELLER-only —
/// reached from `InquiryDetailScreen`'s "Find Matching Buyers" action,
/// which is itself only shown for a SELLER inquiry.
class InquiryMatchesScreen extends ConsumerStatefulWidget {
  const InquiryMatchesScreen({super.key, required this.inquiryId});

  final String inquiryId;

  @override
  ConsumerState<InquiryMatchesScreen> createState() => _InquiryMatchesScreenState();
}

class _InquiryMatchesScreenState extends ConsumerState<InquiryMatchesScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(inquiryMatchesControllerProvider.notifier).load(widget.inquiryId));
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(inquiryMatchesControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Matching Buyers')),
      body: SafeArea(child: _buildBody(context, state)),
    );
  }

  Widget _buildBody(BuildContext context, InquiryMatchesState state) {
    switch (state.status) {
      case InquiryMatchesStatus.initial:
      case InquiryMatchesStatus.loading:
        return const LoadingView(message: 'Finding matching buyers…');
      case InquiryMatchesStatus.error:
        return ErrorView(
          message: state.errorMessage ?? 'Something went wrong.',
          onRetry: () => ref.read(inquiryMatchesControllerProvider.notifier).load(widget.inquiryId),
        );
      case InquiryMatchesStatus.empty:
        return const EmptyView(message: 'No matching buyers found.');
      case InquiryMatchesStatus.success:
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: state.matches.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) => _MatchCard(match: state.matches[index]),
        );
    }
  }
}

class _MatchCard extends StatelessWidget {
  const _MatchCard({required this.match});

  final InquiryMatch match;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(RoutePaths.customerDetail(match.customerId)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(match.customerName, style: theme.textTheme.titleMedium),
                    if (match.customerMobile != null) ...[
                      const SizedBox(height: 2),
                      Text('Mobile: ${match.customerMobile}', style: theme.textTheme.bodyMedium),
                    ],
                    if (match.preferredCity != null) ...[
                      const SizedBox(height: 8),
                      Text(match.preferredCity!, style: theme.textTheme.bodyMedium),
                    ],
                    if (match.preferredPincode != null)
                      Text('Pincode: ${match.preferredPincode}', style: theme.textTheme.bodySmall),
                    if (match.maxBudget != null)
                      Text('Budget: ${match.maxBudget}', style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Chip(
                label: Text('${match.matchingScore}% Match'),
                backgroundColor: theme.colorScheme.primaryContainer,
                labelStyle: TextStyle(color: theme.colorScheme.onPrimaryContainer, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
