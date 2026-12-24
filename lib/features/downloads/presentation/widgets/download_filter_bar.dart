import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_style.dart';

enum DownloadFilter {
  all('All'),
  video('Video'),
  audio('Audio');

  const DownloadFilter(this.label);
  final String label;
}

class DownloadFilterBar extends StatelessWidget {
  const DownloadFilterBar({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final DownloadFilter selected;
  final ValueChanged<DownloadFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: [
        for (final filter in DownloadFilter.values)
          ChoiceChip(
            label: Text(filter.label),
            selected: filter == selected,
            onSelected: (_) => onChanged(filter),
            showCheckmark: false,
            materialTapTargetSize: MaterialTapTargetSize.padded,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            labelStyle: context.style.itemTitle.copyWith(
              fontSize: 14,
              color: filter == selected
                  ? context.style.onAccent
                  : context.style.text,
            ),
            backgroundColor: context.style.mint,
            selectedColor: context.style.text,
            side: BorderSide(
              color: filter == selected
                  ? context.style.text
                  : context.style.mint,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
      ],
    );
  }
}
