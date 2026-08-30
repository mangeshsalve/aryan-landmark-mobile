import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/widgets/empty_view.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../data/application_user_repository.dart';
import '../../data/models/application_user_summary.dart';

/// Picker for `POST /inquiries/{id}/assign`'s `assignedToUserId`. Backed
/// by `GET /users` via the minimal `applicationUserRepositoryProvider` —
/// not a general Users feature (CLAUDE.md Phase 6 section 20).
Future<ApplicationUserSummary?> showApplicationUserPickerSheet(BuildContext context) {
  return showModalBottomSheet<ApplicationUserSummary>(
    context: context,
    isScrollControlled: true,
    builder: (context) => const _ApplicationUserPickerSheet(),
  );
}

class _ApplicationUserPickerSheet extends ConsumerStatefulWidget {
  const _ApplicationUserPickerSheet();

  @override
  ConsumerState<_ApplicationUserPickerSheet> createState() => _ApplicationUserPickerSheetState();
}

class _ApplicationUserPickerSheetState extends ConsumerState<_ApplicationUserPickerSheet> {
  Timer? _debounce;
  List<ApplicationUserSummary>? _results;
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

  Future<void> _search(String query) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final repository = ref.read(applicationUserRepositoryProvider);
      final results = await repository.search(query);
      if (!mounted) return;
      setState(() {
        _results = results;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not load employees.';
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
              Text('Assign To', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              TextField(
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Search employees',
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
    if (results.isEmpty) return const EmptyView(message: 'No matching employees found.');
    return ListView.separated(
      controller: scrollController,
      itemCount: results.length,
      separatorBuilder: (context, index) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final user = results[index];
        return ListTile(
          title: Text(user.name),
          trailing: user.role != null
              ? Chip(label: Text(user.role!.label), visualDensity: VisualDensity.compact)
              : null,
          onTap: () => Navigator.of(context).pop(user),
        );
      },
    );
  }
}
