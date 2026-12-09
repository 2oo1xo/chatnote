import 'package:flutter/material.dart';

import '../date_filter.dart';

class DateFilterBar extends StatelessWidget {
  final DateFilter current;
  final ValueChanged<DateFilter> onChanged;

  const DateFilterBar({super.key, required this.current, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Container(
      height: 44,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          for (final filter in DateFilter.values)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
              child: ChoiceChip(
                label: Text(
                  filter.label,
                  style: TextStyle(
                    fontSize: 12,
                    color: filter == current ? Colors.white : Colors.grey.shade700,
                  ),
                ),
                selected: filter == current,
                selectedColor: primary,
                backgroundColor: Colors.grey.shade100,
                side: BorderSide.none,
                onSelected: (_) => onChanged(filter),
              ),
            ),
        ],
      ),
    );
  }
}
