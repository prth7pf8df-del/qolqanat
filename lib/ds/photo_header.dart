import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter/services.dart';

import 'components.dart';
import 'tokens.dart';

/// Collapsing photo header for detail screens: full-bleed photo, title
/// over a dark fade, round glass buttons on top.
class PhotoSliverHeader extends StatelessWidget {
  const PhotoSliverHeader({
    super.key,
    required this.title,
    required this.photo,
    this.subtitle,
    this.expandedHeight = 260,
    this.actions = const [],
  });
  final String title;
  final String? subtitle;
  final String photo;
  final double expandedHeight;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    const c = QColors.light;
    return SliverAppBar(
      pinned: true,
      stretch: true,
      expandedHeight: expandedHeight,
      backgroundColor: c.forest,
      foregroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      systemOverlayStyle: SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent),
      leadingWidth: 64,
      leading: Navigator.of(context).canPop()
          ? Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Center(
                child: QGlassButton(
                  icon: LucideIcons.arrowLeft,
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ),
            )
          : null,
      actions: [...actions, const SizedBox(width: 8)],
      flexibleSpace: LayoutBuilder(
        builder: (context, constraints) {
          final top = MediaQuery.paddingOf(context).top;
          final collapsed = constraints.maxHeight <= kToolbarHeight + top + 8;
          return FlexibleSpaceBar(
            collapseMode: CollapseMode.parallax,
            titlePadding: EdgeInsetsDirectional.only(
              start: collapsed ? 64 : 20,
              end: 20,
              bottom: collapsed ? 16 : 18,
            ),
            expandedTitleScale: 1.35,
            title: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: collapsed ? 1 : 2,
                  overflow: TextOverflow.ellipsis,
                  style: QType.titleM.copyWith(color: Colors.white, fontSize: 18, height: 1.15),
                ),
                if (subtitle != null && !collapsed)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: QType.caption.copyWith(color: const Color(0xD9FFFFFF), fontSize: 9.5),
                    ),
                  ),
              ],
            ),
            background: QPhoto(source: photo, overlay: true),
          );
        },
      ),
    );
  }
}
