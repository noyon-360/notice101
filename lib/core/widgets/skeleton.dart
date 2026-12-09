import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';

/// Grey placeholder cards shown while notices load (Figma: 4 · Loading).
class SkeletonList extends StatelessWidget {
  const SkeletonList({super.key, this.count = 5});

  final int count;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    return Semantics(
      label: 'a11y.loading'.tr(),
      child: ExcludeSemantics(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            spacing.screen,
            spacing.xs,
            spacing.screen,
            spacing.screen,
          ),
          child: Column(
            children: [
              for (var i = 0; i < count; i++) ...[
                if (i > 0) SizedBox(height: spacing.listGap),
                const _SkeletonCard(),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final colors = context.colors;
    return Container(
      padding: EdgeInsets.all(spacing.cardPadding),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(context.radii.card),
        border: Border.all(color: colors.border, width: spacing.borderThin),
      ),
      child: Row(
        children: [
          _Block(
            width: spacing.iconTile,
            height: spacing.iconTile,
            radius: context.radii.tile,
          ),
          SizedBox(width: spacing.md),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Block(
                width: spacing.skeletonLineLong,
                height: spacing.skeletonLineHeight,
              ),
              SizedBox(height: spacing.sm),
              _Block(
                width: spacing.skeletonLineShort,
                height: spacing.skeletonLineHeightSmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One grey rounded rectangle. Bars are fully rounded (radius = height / 2).
class _Block extends StatelessWidget {
  const _Block({required this.width, required this.height, this.radius});

  final double width;
  final double height;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: context.colors.skeleton,
        borderRadius: BorderRadius.circular(radius ?? height / 2),
      ),
    );
  }
}
