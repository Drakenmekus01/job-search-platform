// File: client/widgets/search_bar.dart
import 'dart:async';
import 'package:flutter/material.dart';
import '../search_function.dart';

class WorkerSearchBar extends StatefulWidget {
  /// Callback to return the search results
  final Function(List<Map<String, dynamic>>) onResults;
  final String hintText;

  const WorkerSearchBar({
    super.key,
    required this.onResults,
    this.hintText = 'Search skill, project, or service',
  });

  @override
  State<WorkerSearchBar> createState() => _WorkerSearchBarState();
}

class _WorkerSearchBarState extends State<WorkerSearchBar> {
  final TextEditingController _controller = TextEditingController();
  final ClientSearch _searchService = ClientSearch();
  bool _loading = false;
  Timer? _debounce;

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () async {
      final query = value.trim().toLowerCase();

      setState(() => _loading = true);
      try {
        final results = query.isEmpty
            ? await _searchService.fetchAllWorkers()
            : await _searchService.searchWorkers(query);
        widget.onResults(results);
      } catch (e) {
        debugPrint('Search error: $e');
        widget.onResults([]);
      } finally {
        if (mounted) setState(() => _loading = false);
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyMedium?.color;

    return SizedBox(
      width: double.infinity,
      child: TextField(
        controller: _controller,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: widget.hintText,
          labelText: widget.hintText,
          labelStyle: TextStyle(color: textColor),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: theme.colorScheme.primary),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: theme.colorScheme.primary, width: 2),
          ),
          suffixIcon: _loading
              ? const Padding(
                  padding: EdgeInsets.all(12),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : _controller.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _controller.clear();
                    _onChanged('');
                  },
                )
              : Icon(Icons.search, color: theme.colorScheme.primary),
        ),
        onChanged: _onChanged, // 🔹 dynamic live search
        onSubmitted: (_) => _onChanged(_controller.text),
      ),
    );
  }
}
