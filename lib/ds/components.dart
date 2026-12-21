import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter/services.dart';

import '../l10n/l10n.dart';
import 'tokens.dart';

const _c = QColors.light;

/// [style] scaled down just enough that the longest word of [text] fits
/// in [maxWidth], so long single words (Кондиционеры, Kazakh compounds)
/// shrink instead of breaking mid-word.
TextStyle fitWords(BuildContext context, String text, TextStyle style, double maxWidth, {double min = 9}) {
  final scaler = MediaQuery.textScalerOf(context);
  var out = style;
  for (final word in text.split(RegExp(r'\s+'))) {
    final tp = TextPainter(
      text: TextSpan(text: word, style: out),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      maxLines: 1,
    )..layout();
    if (tp.width > maxWidth * 0.97) {
      out = out.copyWith(fontSize: (out.fontSize! * maxWidth * 0.94 / tp.width).clamp(min, style.fontSize!));
    }
  }
  return out;
}

/// White card on the off-white canvas: hairline, soft green-tinted shadow,
/// large radius. Pressable when [onTap] is set, with a gentle scale.
class QCard extends StatelessWidget {
  const QCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(QSpace.s4),
    this.radius = QRadius.lg,
    this.color,
    this.shadow = true,
    this.border = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? color;
  final bool shadow;
  final bool border;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      decoration: BoxDecoration(
        color: color ?? _c.surface0,
        borderRadius: BorderRadius.circular(radius),
        border: border ? Border.all(color: _c.line) : null,
        boxShadow: shadow ? QShadow.card : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
    if (onTap == null) return card;
    return Pressable(child: card);
  }
}

/// Scales its child down slightly while pressed. Purely visual: the tap
/// itself is handled by the child.
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.child, this.scale = 0.98});
  final Widget child;
  final double scale;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => setState(() => _down = true),
      onPointerUp: (_) => setState(() => _down = false),
      onPointerCancel: (_) => setState(() => _down = false),
      child: AnimatedScale(
        scale: _down ? widget.scale : 1,
        duration: QMotion.of(context, QMotion.press),
        curve: QMotion.enter,
        child: widget.child,
      ),
    );
  }
}

/// A photo from the bundle (`assets/...`) or the network, with a quiet
/// placeholder while loading and on failure.
class QPhoto extends StatelessWidget {
  const QPhoto({
    super.key,
    required this.source,
    this.width,
    this.height,
    this.radius = 0,
    this.fit = BoxFit.cover,
    this.overlay = false,
    this.placeholderIcon = LucideIcons.image,
  });

  final String? source;
  final double? width;
  final double? height;
  final double radius;
  final BoxFit fit;

  /// Dark gradient at the bottom so white text on top stays readable.
  final bool overlay;
  final IconData placeholderIcon;

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: width,
      height: height,
      color: _c.surface100,
      alignment: Alignment.center,
      child: Icon(placeholderIcon, color: _c.inkSubtle),
    );
    final src = source ?? '';
    Widget image;
    if (src.isEmpty) {
      image = placeholder;
    } else {
      // Decode the photo at about the size it is shown, not at its full
      // resolution: a 1080 px photo in a 48 px thumbnail otherwise costs
      // megabytes of memory and a long decode that makes scrolling stutter.
      Widget photo(double? boxWidth, double? boxHeight) {
        final decodeWidth = _decodeWidth(context, boxWidth, boxHeight);
        if (src.startsWith('http')) {
          return CachedNetworkImage(
            imageUrl: src,
            width: width,
            height: height,
            fit: fit,
            memCacheWidth: decodeWidth,
            fadeInDuration: QMotion.of(context, QMotion.state),
            placeholder: (_, _) => placeholder,
            errorWidget: (_, _, _) => placeholder,
          );
        }
        return Image.asset(
          src,
          width: width,
          height: height,
          fit: fit,
          cacheWidth: decodeWidth,
          gaplessPlayback: true,
          errorBuilder: (_, _, _) => placeholder,
        );
      }

      final fixedWidth = width != null && width!.isFinite;
      image = fixedWidth
          ? photo(width, height)
          : LayoutBuilder(
              builder: (_, constraints) => photo(
                constraints.maxWidth,
                height ?? constraints.maxHeight,
              ),
            );
    }
    if (overlay) {
      image = Stack(
        fit: StackFit.passthrough,
        children: [
          image,
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.35, 1],
                  colors: [Color(0x00000000), Color(0xB0101A14)],
                ),
              ),
            ),
          ),
        ],
      );
    }
    if (radius == 0) return image;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: image,
    );
  }
}

extension on QPhoto {
  /// Width in physical pixels to decode the photo at, or null to keep the
  /// photo's own size when the box has no known width.
  ///
  /// With [BoxFit.cover] a landscape photo in a square or tall box is
  /// sized by its height, so the width allows for photos up to 3:2.
  int? _decodeWidth(BuildContext context, double? w, double? h) {
    if (w == null || !w.isFinite || w <= 0) return null;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final logical = h != null && h.isFinite && h > 0 && h * 1.5 > w ? h * 1.5 : w;
    return (logical * dpr).ceil();
  }
}

/// Round avatar: the photo when there is one, otherwise initials on a
/// brand tint.
class QAvatar extends StatelessWidget {
  const QAvatar({super.key, required this.name, this.url, this.size = 52});
  final String name;
  final String? url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final parts = name.trim().split(RegExp(r'\s+'));
    final initials = parts
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p.characters.first.toUpperCase())
        .join();
    final fallback = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: _c.brandTint, shape: BoxShape.circle),
      child: Text(
        initials.isEmpty ? 'Q' : initials,
        style: QType.titleS.copyWith(
          color: _c.brand,
          fontSize: size * 0.34,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
    if (url == null || url!.isEmpty) return fallback;
    return ClipOval(
      child: CachedNetworkImage(
        imageUrl: url!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        // Decoded near its shown size; 1.5x leaves room for landscape photos.
        memCacheWidth: (size * 1.5 * MediaQuery.devicePixelRatioOf(context)).ceil(),
        placeholder: (_, _) => fallback,
        errorWidget: (_, _, _) => fallback,
      ),
    );
  }
}

/// Section title with an optional trailing action ("See all").
class QSectionHeader extends StatelessWidget {
  const QSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.action,
    this.onAction,
    this.padding = const EdgeInsets.fromLTRB(QSpace.page, 28, QSpace.page, 12),
  });

  final String title;
  final String? subtitle;
  final String? action;
  final VoidCallback? onAction;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        // Baseline keeps the action text on the title's line even though
        // the button itself is taller (48px tap target).
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: QType.titleL.copyWith(color: _c.ink)),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: QType.body.copyWith(color: _c.inkMuted),
                  ),
                ],
              ],
            ),
          ),
          if (action != null && onAction != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(action!),
                  const SizedBox(width: 2),
                  const Icon(LucideIcons.arrowRight, size: 16),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Small rounded label. Variants keep verification, promotion and demo
/// content visually distinct.
enum QBadgeKind { verified, sponsored, demo, neutral, success, warning, danger }

class QBadge extends StatelessWidget {
  const QBadge({
    super.key,
    required this.label,
    this.kind = QBadgeKind.neutral,
    this.icon,
    this.onDark = false,
  });

  final String label;
  final QBadgeKind kind;
  final IconData? icon;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, defaultIcon) = switch (kind) {
      QBadgeKind.verified => (_c.verifiedTint, _c.verified, LucideIcons.badgeCheck),
      QBadgeKind.sponsored => (_c.sponsoredTint, _c.sponsored, LucideIcons.megaphone),
      QBadgeKind.demo => (_c.surface100, _c.inkMuted, LucideIcons.flaskConical),
      QBadgeKind.success => (_c.brandTint, _c.success, null),
      QBadgeKind.warning => (_c.warningTint, _c.warning, null),
      QBadgeKind.danger => (_c.dangerTint, _c.danger, null),
      QBadgeKind.neutral => (
        onDark ? const Color(0x26FFFFFF) : _c.surface100,
        onDark ? Colors.white : _c.inkMuted,
        null,
      ),
    };
    final i = icon ?? defaultIcon;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(QRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (i != null) ...[
            Icon(i, size: 13, color: fg),
            const SizedBox(width: 4),
          ],
          // Shrinks to an ellipsis when the badge has less room than its
          // label, e.g. «Ожидает подтверждения» on a narrow phone.
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: QType.caption.copyWith(color: fg, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

/// Star + rating + review count, or "New" when there are no reviews.
class QRating extends StatelessWidget {
  const QRating({
    super.key,
    required this.rating,
    required this.count,
    this.onDark = false,
  });
  final double rating;
  final int count;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fg = onDark ? Colors.white : _c.ink;
    final muted = onDark ? const Color(0xCCFFFFFF) : _c.inkMuted;
    if (count == 0) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(LucideIcons.sparkles, size: 14, color: _c.accent),
          const SizedBox(width: 4),
          // Flexible: on narrow phones with large text the card leaves
          // less room than the label needs.
          Flexible(
            child: Text(
              l10n.newPro,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: QType.caption.copyWith(color: muted, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.star_rounded, size: 16, color: _c.star),
        const SizedBox(width: 3),
        Text(
          rating.toStringAsFixed(1),
          style: QType.label.copyWith(color: fg, fontSize: 13),
        ),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            '(${l10n.reviewsCount(count)})',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: QType.caption.copyWith(color: muted),
          ),
        ),
      ],
    );
  }
}

/// Pill-shaped search field. With [onTap] it acts as a button that opens
/// the search screen instead of accepting text.
class QSearchField extends StatelessWidget {
  const QSearchField({
    super.key,
    required this.hint,
    this.controller,
    this.onTap,
    this.onChanged,
    this.onSubmitted,
    this.trailing,
    this.autofocus = false,
  });

  final String hint;
  final TextEditingController? controller;
  final VoidCallback? onTap;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final Widget? trailing;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final decoration = BoxDecoration(
      color: _c.surface0,
      borderRadius: BorderRadius.circular(QRadius.md),
      border: Border.all(color: _c.line),
      boxShadow: QShadow.card,
    );
    if (onTap != null) {
      return Semantics(
        button: true,
        label: hint,
        child: Pressable(
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              height: 54,
              decoration: decoration,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Icon(LucideIcons.search, color: _c.brand),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      hint,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: QType.body.copyWith(color: _c.inkSubtle, fontSize: 15),
                    ),
                  ),
                  ?trailing,
                ],
              ),
            ),
          ),
        ),
      );
    }
    return Container(
      height: 54,
      decoration: decoration,
      child: TextField(
        controller: controller,
        autofocus: autofocus,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        textInputAction: TextInputAction.search,
        style: QType.body.copyWith(fontSize: 15, color: _c.ink),
        decoration: InputDecoration(
          hintText: hint,
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 17),
          prefixIcon: Icon(LucideIcons.search, color: _c.brand),
          suffixIcon: trailing,
        ),
      ),
    );
  }
}

/// Shimmering placeholder block for loading states.
class QSkeleton extends StatefulWidget {
  const QSkeleton({super.key, this.width, this.height = 16, this.radius = QRadius.sm});
  final double? width;
  final double height;
  final double radius;

  @override
  State<QSkeleton> createState() => _QSkeletonState();
}

class _QSkeletonState extends State<QSkeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _ctrl.stop();
    } else if (!_ctrl.isAnimating) {
      _ctrl.repeat();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Own layer, so each shimmer frame repaints only this block and not
    // the whole screen around it.
    return RepaintBoundary(
      child: AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        final t = _ctrl.value;
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            gradient: LinearGradient(
              begin: Alignment(-1.5 + 3 * t, 0),
              end: Alignment(-0.5 + 3 * t, 0),
              colors: [_c.surface100, const Color(0xFFF8FAF7), _c.surface100],
            ),
          ),
        );
      },
      ),
    );
  }
}

/// Friendly full-width message for empty or failed sections.
class QMessage extends StatelessWidget {
  const QMessage({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.action,
    this.onAction,
    this.compact = false,
    this.tone = QBadgeKind.neutral,
  });

  final IconData icon;
  final String title;
  final String? message;
  final String? action;
  final VoidCallback? onAction;
  final bool compact;
  final QBadgeKind tone;

  @override
  Widget build(BuildContext context) {
    final iconBg = tone == QBadgeKind.danger ? _c.dangerTint : _c.brandTint;
    final iconFg = tone == QBadgeKind.danger ? _c.danger : _c.brand;
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: compact ? 48 : 72,
          height: compact ? 48 : 72,
          decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
          child: Icon(icon, color: iconFg, size: compact ? 22 : 30),
        ),
        SizedBox(height: compact ? 12 : 18),
        Text(
          title,
          textAlign: TextAlign.center,
          style: (compact ? QType.titleS : QType.titleM).copyWith(color: _c.ink),
        ),
        if (message != null) ...[
          const SizedBox(height: 6),
          Text(
            message!,
            textAlign: TextAlign.center,
            style: QType.body.copyWith(color: _c.inkMuted),
          ),
        ],
        if (action != null && onAction != null) ...[
          SizedBox(height: compact ? 12 : 20),
          compact
              ? TextButton(onPressed: onAction, child: Text(action!))
              : FilledButton(onPressed: onAction, child: Text(action!)),
        ],
      ],
    );
    if (compact) {
      return QCard(
        shadow: false,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: SizedBox(width: double.infinity, child: content),
      );
    }
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: content,
        ),
      ),
    );
  }
}

/// Floating pill navigation bar used by the main shell.
class QNavItem {
  const QNavItem({required this.icon, required this.activeIcon, required this.label});
  final IconData icon;
  final IconData activeIcon;
  final String label;
}

class QNavBar extends StatelessWidget {
  const QNavBar({
    super.key,
    required this.items,
    required this.index,
    required this.onTap,
  });

  final List<QNavItem> items;
  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final duration = QMotion.of(context, QMotion.state);
    final bottom = MediaQuery.of(context).padding.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottom > 0 ? bottom : 12),
      child: Container(
        height: 68,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: _c.surface0,
          borderRadius: BorderRadius.circular(QRadius.xl),
          border: Border.all(color: _c.line),
          boxShadow: QShadow.floating,
        ),
        child: Row(
          children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                flex: i == index ? 5 : 2,
                child: Semantics(
                  selected: i == index,
                  button: true,
                  label: items[i].label,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      if (i != index) HapticFeedback.selectionClick();
                      onTap(i);
                    },
                    child: Center(
                      child: AnimatedContainer(
                        duration: duration,
                        curve: QMotion.enter,
                        height: 48,
                        padding: EdgeInsets.symmetric(horizontal: i == index ? 14 : 0),
                        decoration: BoxDecoration(
                          color: i == index ? _c.forest : Colors.transparent,
                          borderRadius: BorderRadius.circular(QRadius.pill),
                        ),
                        // While a tab shrinks back to an icon its padding is
                        // still animating, so the icon scales down instead of
                        // overflowing the narrow slot.
                        child: i != index
                            ? FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Icon(items[i].icon, size: 23, color: _c.inkMuted),
                              )
                            : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              items[i].activeIcon,
                              size: 23,
                              color: Colors.white,
                            ),
                            ...[
                              const SizedBox(width: 8),
                              // Long labels (kk "Тапсырыстар") shrink a little instead of being cut.
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    items[i].label,
                                    textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.1),
                                    maxLines: 1,
                                    softWrap: false,
                                    style: QType.label.copyWith(color: Colors.white, fontSize: 13),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Sticky bottom bar holding a screen's main action.
class QActionBar extends StatelessWidget {
  const QActionBar({super.key, required this.child, this.leading});
  final Widget child;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _c.surface0,
        border: Border(top: BorderSide(color: _c.line)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Row(
            children: [
              if (leading != null) ...[leading!, const SizedBox(width: 16)],
              Expanded(child: child),
            ],
          ),
        ),
      ),
    );
  }
}

/// Round translucent icon button for use over photos and dark headers.
class QGlassButton extends StatelessWidget {
  const QGlassButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.dark = false,
  });
  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, size: 21),
      style: IconButton.styleFrom(
        backgroundColor: dark ? const Color(0x26FFFFFF) : const Color(0xF2FFFFFF),
        foregroundColor: dark ? Colors.white : _c.ink,
        fixedSize: const Size(44, 44),
      ),
    );
  }
}
