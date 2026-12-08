import 'package:flutter/material.dart';
import '../models/equipment.dart';
import '../models/lab_type.dart';
import '../models/loan_request.dart';
import '../theme/sipelab_theme.dart';

class SipelabStatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color accentColor;

  const SipelabStatCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    this.accentColor = SipelabPalette.primaryBlue,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: SipelabPalette.surfaceWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: SipelabPalette.borderBlue),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: accentColor, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: SipelabPalette.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: SipelabPalette.textDark,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class LabCategoryBadge extends StatelessWidget {
  final LabCategory category;

  const LabCategoryBadge({super.key, required this.category});

  IconData get _icon {
    switch (category) {
      case LabCategory.kimia:
        return Icons.science_outlined;
      case LabCategory.fisika:
        return Icons.bolt_outlined;
      case LabCategory.biologiMikrobiologi:
        return Icons.biotech_outlined;
      case LabCategory.komputer:
        return Icons.computer_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFE0F2FE),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_icon, size: 14, color: SipelabPalette.primaryNavy),
          const SizedBox(width: 5),
          Text(
            category.label,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: SipelabPalette.primaryNavy,
            ),
          ),
        ],
      ),
    );
  }
}

class LoanStatusBadge extends StatelessWidget {
  final LoanStatus status;

  const LoanStatusBadge({super.key, required this.status});

  Color get _color {
    switch (status) {
      case LoanStatus.pending:
        return const Color(0xFFD97706);
      case LoanStatus.approved:
        return const Color(0xFF0284C7);
      case LoanStatus.rejected:
        return const Color(0xFFDC2626);
      case LoanStatus.returned:
        return const Color(0xFF15803D);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _color.withValues(alpha: 0.35)),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: _color,
        ),
      ),
    );
  }
}

class ConditionBadge extends StatelessWidget {
  final EquipmentCondition condition;

  const ConditionBadge({super.key, required this.condition});

  Color get _color {
    switch (condition) {
      case EquipmentCondition.baik:
        return const Color(0xFF0369A1);
      case EquipmentCondition.perluKalibrasi:
        return const Color(0xFFD97706);
      case EquipmentCondition.rusakRingan:
        return const Color(0xFFDC2626);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        condition.label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: _color,
        ),
      ),
    );
  }
}

class SipelabResponsiveGrid extends StatelessWidget {
  final int itemCount;
  final Widget Function(BuildContext context, int index) itemBuilder;
  final double spacing;

  const SipelabResponsiveGrid({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.spacing = 12,
  });

  int _columnsForWidth(double width) {
    if (width >= 1100) return 3;
    if (width >= 700) return 2;
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = _columnsForWidth(constraints.maxWidth);
        if (columns == 1) {
          return ListView.separated(
            itemCount: itemCount,
            separatorBuilder: (_, _) => SizedBox(height: spacing),
            itemBuilder: itemBuilder,
          );
        }

        final rows = (itemCount / columns).ceil();
        return ListView.separated(
          itemCount: rows,
          separatorBuilder: (_, _) => SizedBox(height: spacing),
          itemBuilder: (context, rowIndex) {
            final start = rowIndex * columns;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: List.generate(columns, (colIndex) {
                final itemIndex = start + colIndex;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: colIndex == 0 ? 0 : spacing / 2,
                      right: colIndex == columns - 1 ? 0 : spacing / 2,
                    ),
                    child: itemIndex < itemCount
                        ? itemBuilder(context, itemIndex)
                        : const SizedBox.shrink(),
                  ),
                );
              }),
            );
          },
        );
      },
    );
  }
}