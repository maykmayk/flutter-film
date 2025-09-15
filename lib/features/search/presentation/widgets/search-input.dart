import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

class SearchInput extends StatelessWidget {
  const SearchInput({
    super.key,
    required this.controller,
    required this.onSearch,
  });

  final TextEditingController controller;
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return TextField(
      controller: controller,
      style: TextStyle(color: scheme.onBackground),
      decoration: InputDecoration(
        hintText: 'Cerca un film...',
        hintStyle: TextStyle(color: scheme.onBackground.withOpacity(0.5)),
        filled: true,
        fillColor: Colors.transparent,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.surface, width: 1.4),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.surface, width: 1.4),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.surface, width: 1.8),
        ),
        suffixIcon: IconButton(
          icon: Icon(LucideIcons.search, color: scheme.surface),
          onPressed: onSearch,
        ),
      ),
      onSubmitted: (_) => onSearch(),
    );
  }
}
