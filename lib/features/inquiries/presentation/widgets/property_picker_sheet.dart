import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/route_paths.dart';
import '../../../../shared/widgets/empty_view.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../properties/data/models/property.dart';
import '../../../properties/data/property_repository.dart';

/// Reuses the existing `propertyRepositoryProvider` — no duplicate
/// Property model or repository (CLAUDE.md Phase 6 sections 7, 29).
/// Returns the selected [Property] via `Navigator.pop`.
///
/// "+ Add Property" (Phase 13) pushes the existing standalone
/// `/properties/create` route — no second creation form — and if it
/// returns a newly-created [Property], that becomes this picker's
/// result too, so the caller (Create/Edit Inquiry) selects it
/// automatically without the user having to search for it.
Future<Property?> showPropertyPickerSheet(BuildContext context) {
  return showModalBottomSheet<Property>(
    context: context,
    isScrollControlled: true,
    builder: (context) => const _PropertyPickerSheet(),
  );
}

class _PropertyPickerSheet extends ConsumerStatefulWidget {
  const _PropertyPickerSheet();

  @override
  ConsumerState<_PropertyPickerSheet> createState() => _PropertyPickerSheetState();
}

class _PropertyPickerSheetState extends ConsumerState<_PropertyPickerSheet> {
  Timer? _debounce;
  List<Property>? _results;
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

  Future<void> _addProperty() async {
    final created = await context.push<Property>(RoutePaths.createProperty);
    if (created != null && mounted) Navigator.of(context).pop(created);
  }

  Future<void> _search(String query) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final repository = ref.read(propertyRepositoryProvider);
      final result = await repository.list(page: 1, search: query);
      if (!mounted) return;
      setState(() {
        _results = result.properties;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not load properties.';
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
              Text('Select Property', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _addProperty,
                icon: const Icon(Icons.add),
                label: const Text('Add Property'),
              ),
              const SizedBox(height: 12),
              TextField(
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Search properties',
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
    if (results.isEmpty) return const EmptyView(message: 'No properties found.');
    return ListView.separated(
      controller: scrollController,
      itemCount: results.length,
      separatorBuilder: (context, index) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final property = results[index];
        return ListTile(
          title: Text(property.propertyCode),
          subtitle: Text([property.propertyType, if (property.city != null) property.city!].join(' • ')),
          onTap: () => Navigator.of(context).pop(property),
        );
      },
    );
  }
}
