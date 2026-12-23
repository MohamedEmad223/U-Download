import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/quality_option_entity.dart';

/// One white card with the three quality choices.
class FormatOptionsCard extends StatelessWidget {
  const FormatOptionsCard({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<QualityOptionEntity> options;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < options.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: AppColors.track),
            _OptionRow(
              option: options[i],
              selected: i == selected,
              onTap: () => onSelected(i),
            ),
          ],
        ],
      ),
    );
  }
}

class _OptionRow extends StatelessWidget {
  const _OptionRow({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final QualityOptionEntity option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          color: selected ? AppColors.mint.withValues(alpha: 0.5) : null,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: selected ? AppColors.green : AppColors.inputBorder,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      option.name,
                      style: AppTextStyles.itemTitle.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(option.hint, style: AppTextStyles.muted),
                  ],
                ),
              ),
              if (option.sizeLabel != null)
                Text(option.sizeLabel!, style: AppTextStyles.muted),
            ],
          ),
        ),
      ),
    );
  }
}
