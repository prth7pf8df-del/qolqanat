import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../ds/tokens.dart';

/// A large, tappable row for picking one option from a short list (city,
/// language). The selected row gets a brand outline and a check mark; the
/// change animates unless the system asks for reduced motion.
class ChoiceTile extends StatelessWidget {
  const ChoiceTile({
    super.key,
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
    this.leading,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const c = QColors.light;
    final duration = QMotion.of(context, QMotion.state);
    return Semantics(
      selected: selected,
      button: true,
      child: AnimatedContainer(
        duration: duration,
        curve: QMotion.enter,
        decoration: BoxDecoration(
          color: selected ? c.brandTint : c.surface0,
          borderRadius: BorderRadius.circular(QRadius.md),
          border: Border.all(
            color: selected ? c.brand : c.line,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(QRadius.md),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: QSpace.s4,
                  vertical: QSpace.s3,
                ),
                child: Row(
                  children: [
                    if (leading != null) ...[
                      leading!,
                      const SizedBox(width: QSpace.s3),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            title,
                            style: QType.label.copyWith(
                              fontSize: 16,
                              color: c.ink,
                            ),
                          ),
                          if (subtitle != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              subtitle!,
                              style: QType.caption.copyWith(color: c.inkMuted),
                            ),
                          ],
                        ],
                      ),
                    ),
                    AnimatedSwitcher(
                      duration: duration,
                      transitionBuilder: (child, anim) =>
                          ScaleTransition(scale: anim, child: child),
                      child: selected
                          ? Icon(
                              LucideIcons.circleCheck,
                              key: const ValueKey(true),
                              color: c.brand,
                              size: 22,
                            )
                          : Icon(
                              Icons.circle_outlined,
                              key: const ValueKey(false),
                              color: c.line,
                              size: 22,
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Compact segmented control for the three app languages.
class SegmentedPills<T> extends StatelessWidget {
  const SegmentedPills({
    super.key,
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onSelected,
  });

  final List<T> values;
  final T selected;
  final String Function(T) labelOf;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    const c = QColors.light;
    final duration = QMotion.of(context, QMotion.state);
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: c.surface100,
        borderRadius: BorderRadius.circular(QRadius.pill),
      ),
      child: Row(
        children: [
          for (final v in values)
            Expanded(
              child: Semantics(
                selected: v == selected,
                button: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onSelected(v),
                  child: AnimatedContainer(
                    duration: duration,
                    curve: QMotion.enter,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: v == selected ? c.surface0 : Colors.transparent,
                      borderRadius: BorderRadius.circular(QRadius.pill),
                      boxShadow: v == selected
                          ? const [
                              BoxShadow(
                                color: Color(0x1414201D),
                                blurRadius: 8,
                                offset: Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    child: Text(
                      labelOf(v),
                      style: QType.label.copyWith(
                        color: v == selected ? c.ink : c.inkMuted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
