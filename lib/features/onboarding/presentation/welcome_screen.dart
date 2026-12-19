import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/locale_controller.dart';
import '../../../core/location/cities.dart';
import '../../../core/widgets/choice_tile.dart';
import '../../../ds/tokens.dart';
import '../../../l10n/l10n.dart';
import '../../location/data/location_controller.dart';
import '../data/onboarding_controller.dart';

/// First launch: pick a language and a city, then browse straight away.
/// No account is needed until the person wants to place an order.
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  City? _city;
  bool _saving = false;

  Future<void> _finish({String? then}) async {
    final city = _city;
    if (city == null || _saving) return;
    setState(() => _saving = true);
    await ref.read(locationControllerProvider.notifier).selectCity(city);
    await ref.read(onboardingControllerProvider.notifier).complete();
    if (!mounted) return;
    if (then != null) {
      context.go('/home');
      context.push(then);
    } else {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    const c = QColors.light;
    final l10n = context.l10n;
    final locale = ref.watch(localeControllerProvider);
    final ready = _city != null && !_saving;

    return Scaffold(
      backgroundColor: c.surface50,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                  sliver: SliverList.list(
                    children: [
                      Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.asset(
                              'assets/images/app_icon_1024.png',
                              width: 44,
                              height: 44,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Qolqanat',
                            style: QType.titleM.copyWith(
                              color: c.brand,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                      Text(
                        l10n.welcomeTitle,
                        style: QType.display.copyWith(color: c.ink),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        l10n.welcomeSubtitle,
                        style: QType.bodyL.copyWith(color: c.inkMuted),
                      ),
                      const SizedBox(height: 28),
                      _Label(l10n.welcomeLanguage),
                      const SizedBox(height: 10),
                      SegmentedPills<Locale>(
                        values: appLanguages,
                        selected: locale,
                        labelOf: languageNativeName,
                        onSelected: (l) => ref
                            .read(localeControllerProvider.notifier)
                            .setLocale(l),
                      ),
                      const SizedBox(height: 28),
                      _Label(l10n.welcomeCity),
                      const SizedBox(height: 10),
                      for (final city in supportedCities) ...[
                        ChoiceTile(
                          title: city.localizedName(l10n),
                          leading: Icon(
                            Icons.location_city_rounded,
                            color: c.brand,
                          ),
                          selected: _city == city,
                          onTap: () => setState(() => _city = city),
                        ),
                        const SizedBox(height: 10),
                      ],
                      const SizedBox(height: 4),
                      Text(
                        l10n.welcomeCityHint,
                        style: QType.caption.copyWith(color: c.inkMuted),
                      ),
                    ],
                  ),
                ),
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: FilledButton(
                            onPressed: ready ? () => _finish() : null,
                            style: FilledButton.styleFrom(
                              backgroundColor: c.brand,
                              foregroundColor: c.onBrand,
                              disabledBackgroundColor: c.surface100,
                              disabledForegroundColor: c.inkMuted,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(QRadius.md),
                              ),
                              textStyle: QType.label.copyWith(fontSize: 16),
                            ),
                            child: Text(
                              _city == null
                                  ? l10n.welcomeChooseCity
                                  : l10n.welcomeStart,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: ready
                              ? () => _finish(then: '/login')
                              : null,
                          child: Text(l10n.welcomeHaveAccount),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    style: QType.caption.copyWith(
      color: QColors.light.inkMuted,
      letterSpacing: 0.8,
      fontWeight: FontWeight.w600,
    ),
  );
}
