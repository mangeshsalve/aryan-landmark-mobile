import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/route_paths.dart';
import '../../../shared/widgets/empty_view.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/loading_view.dart';
import '../application/inquiry_matches_controller.dart';
import '../application/inquiry_matches_state.dart';
import '../data/models/inquiry.dart';
import '../data/models/inquiry_match.dart';

/// Fetches `GET /inquiries/{inquiryId}/matches` using the route's
/// [inquiryId] — the only authoritative source (CLAUDE.md Phase 12 Part
/// 13: no match list is ever passed via route `extra`). Bidirectional as
/// of Phase 19A: a SELLER source shows matching BUYER inquiries, a BUYER
/// source shows matching SELLER inquiries — [sourceType] (passed by the
/// pushing `InquiryDetailScreen`, which already knows it) decides which
/// wording and result layout apply, since an empty result list carries no
/// direction information of its own to infer it from.
class InquiryMatchesScreen extends ConsumerStatefulWidget {
  const InquiryMatchesScreen({super.key, required this.inquiryId, required this.sourceType});

  final String inquiryId;
  final InquiryType? sourceType;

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
    final sourceType = widget.sourceType;
    if (sourceType == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Matches')),
        body: const SafeArea(
          child: ErrorView(message: 'Could not determine the inquiry type. Go back and try again.'),
        ),
      );
    }

    final isSeller = sourceType == InquiryType.seller;
    final state = ref.watch(inquiryMatchesControllerProvider);

    return Scaffold(
      appBar: AppBar(title: Text(isSeller ? 'Matching Buyers' : 'Matching Sellers')),
      body: SafeArea(child: _buildBody(context, state, isSeller)),
    );
  }

  Widget _buildBody(BuildContext context, InquiryMatchesState state, bool isSeller) {
    switch (state.status) {
      case InquiryMatchesStatus.initial:
      case InquiryMatchesStatus.loading:
        return LoadingView(message: isSeller ? 'Finding matching buyers…' : 'Finding matching properties…');
      case InquiryMatchesStatus.error:
        return ErrorView(
          message: state.errorMessage ?? 'Something went wrong.',
          onRetry: () => ref.read(inquiryMatchesControllerProvider.notifier).load(widget.inquiryId),
        );
      case InquiryMatchesStatus.empty:
        return EmptyView(message: isSeller ? 'No matching buyers found.' : 'No matching sellers found.');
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
    final isSellerMatch = match.inquiryType == InquiryType.seller;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(RoutePaths.inquiryDetail(match.inquiryId)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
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
                        // city/state/pincode/locality are populated on
                        // BOTH match types now (openapi.yaml, this phase)
                        // — unlike the old buyer-only preferredCity/
                        // preferredPincode. maxBudget stays BUYER-only,
                        // so `!isSellerMatch` still guards that one.
                        if (match.city != null) ...[
                          const SizedBox(height: 8),
                          Text(match.city!, style: theme.textTheme.bodyMedium),
                        ],
                        if (match.locality != null)
                          Text(match.locality!, style: theme.textTheme.bodySmall),
                        if (match.pincode != null)
                          Text('Pincode: ${match.pincode}', style: theme.textTheme.bodySmall),
                        if (!isSellerMatch && match.maxBudget != null)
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
              // Secondary action only — primary navigation (the whole card)
              // always goes to the matched inquiry (CLAUDE.md Phase 19B
              // Part 5). Only ever present for a SELLER-type match.
              if (isSellerMatch && match.propertyId != null) ...[
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => context.push(RoutePaths.propertyDetail(match.propertyId!)),
                    icon: const Icon(Icons.home_work_outlined, size: 18),
                    label: const Text('View Property'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
