import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../domain/usecases/period_resolver.dart';
import 'period_filter.dart';

/// Bar pemilih periode: navigasi prev/label/next + mode Hari–Tahun.
class PeriodSelectorBar extends ConsumerWidget {
  const PeriodSelectorBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(periodFilterProvider);
    final notifier = ref.read(periodFilterProvider.notifier);
    final range = filter.range;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            _RoundNavButton(
              icon: Icons.chevron_left_rounded,
              tooltip: 'Periode sebelumnya',
              onPressed: () => notifier.shift(-1),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _PeriodLabelButton(
                label: range.label,
                onPressed: notifier.goToday,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            _RoundNavButton(
              icon: Icons.chevron_right_rounded,
              tooltip: 'Periode berikutnya',
              onPressed: () => notifier.shift(1),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        SegmentedButton<PeriodMode>(
          showSelectedIcon: false,
          onSelectionChanged: (selection) => notifier.setMode(selection.first),
          segments: [
            for (final mode in PeriodMode.values)
              ButtonSegment(value: mode, label: Text(mode.label)),
          ],
          selected: {filter.mode},
          style: const ButtonStyle(
            visualDensity: VisualDensity.compact,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
      ],
    );
  }
}

class _RoundNavButton extends StatelessWidget {
  const _RoundNavButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Tooltip(
      message: tooltip,
      child: SizedBox(
        width: 40,
        height: 40,
        child: OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: const Size(40, 40),
            foregroundColor: AppColors.textPrimary,
            side: BorderSide(
              color: enabled ? AppColors.border : AppColors.separator,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            ),
          ),
          child: Icon(icon, size: 20),
        ),
      ),
    );
  }
}

class _PeriodLabelButton extends StatelessWidget {
  const _PeriodLabelButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          foregroundColor: AppColors.textPrimary,
          backgroundColor: AppColors.surface,
          side: const BorderSide(color: AppColors.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          ),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
