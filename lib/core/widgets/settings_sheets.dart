import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../ds/tokens.dart';
import '../../features/location/data/location_controller.dart';
import '../../l10n/l10n.dart';
import '../l10n/locale_controller.dart';
import '../location/cities.dart';
import 'choice_tile.dart';

Future<void> showLanguageSheet(BuildContext context, WidgetRef ref) {
  return _showPickerSheet(
    context,
    builder: (sheetContext) => Consumer(
      builder: (context, ref, _) {
        final current = ref.watch(localeControllerProvider);
        return _SheetBody(
          title: context.l10n.settingsLanguage,
          children: [
            for (final locale in appLanguages)
              ChoiceTile(
                title: languageNativeName(locale),
                selected: current.languageCode == locale.languageCode,
                onTap: () async {
                  await ref
                      .read(localeControllerProvider.notifier)
                      .setLocale(locale);
                  if (sheetContext.mounted) Navigator.pop(sheetContext);
                },
              ),
          ],
        );
      },
    ),
  );
}

Future<void> showCitySheet(BuildContext context, WidgetRef ref) {
  return _showPickerSheet(
    context,
    builder: (sheetContext) => Consumer(
      builder: (context, ref, _) {
        final l10n = context.l10n;
        final current = ref.watch(locationControllerProvider).city;
        return _SheetBody(
          title: l10n.settingsCity,
          subtitle: l10n.citySheetHint,
          children: [
            for (final city in supportedCities)
              ChoiceTile(
                title: city.localizedName(l10n),
                leading: Icon(
                  LucideIcons.building2,
                  color: QColors.light.brand,
                ),
                selected: current == city,
                onTap: () async {
                  if (current != city) {
                    await ref
                        .read(locationControllerProvider.notifier)
                        .selectCity(city);
                  }
                  if (sheetContext.mounted) Navigator.pop(sheetContext);
                },
              ),
          ],
        );
      },
    ),
  );
}

Future<void> _showPickerSheet(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: QColors.light.surface50,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(QRadius.lg)),
    ),
    builder: builder,
  );
}

class _SheetBody extends StatelessWidget {
  const _SheetBody({
    required this.title,
    required this.children,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    const c = QColors.light;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: QType.titleM.copyWith(color: c.ink)),
            if (subtitle != null) ...[
              const SizedBox(height: 6),
              Text(subtitle!, style: QType.body.copyWith(color: c.inkMuted)),
            ],
            const SizedBox(height: 16),
            for (final child in children) ...[
              child,
              const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }
}
