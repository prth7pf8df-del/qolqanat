import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/locale_controller.dart';
import '../../../core/location/cities.dart';
import '../../../core/widgets/choice_tile.dart';
import '../../../core/media/photos.dart';
import '../../../ds/components.dart';
import '../../../ds/logo.dart';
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
    final size = MediaQuery.sizeOf(context);
    final photoHeight = (size.height * 0.42).clamp(260.0, 420.0);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: c.forest,
        body: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: SizedBox(
                height: photoHeight,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    const QPhoto(source: Photos.welcome),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0x66123D2B), Color(0x00123D2B), Color(0xF2123D2B)],
                          stops: [0, 0.35, 1],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 24,
                      right: 24,
                      top: MediaQuery.paddingOf(context).top + 16,
                      child: const Align(
                        alignment: Alignment.centerLeft,
                        child: QLogo(size: 38, onDark: true),
                      ),
                    ),
                    Positioned(
                      left: 24,
                      right: 24,
                      bottom: 28,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.welcomeTitle, style: QType.hero.copyWith(color: Colors.white)),
                          const SizedBox(height: 10),
                          Text(
                            l10n.welcomeSubtitle,
                            style: QType.bodyL.copyWith(color: const Color(0xE6FFFFFF)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverFillRemaining(
              hasScrollBody: false,
              child: Container(
                decoration: BoxDecoration(
                  color: c.surface50,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(QRadius.xl)),
                ),
                padding: EdgeInsets.fromLTRB(24, 28, 24, 16 + MediaQuery.paddingOf(context).bottom),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Label(l10n.welcomeLanguage),
                        const SizedBox(height: 10),
                        SegmentedPills<Locale>(
                          values: appLanguages,
                          selected: locale,
                          labelOf: languageNativeName,
                          onSelected: (l) => ref.read(localeControllerProvider.notifier).setLocale(l),
                        ),
                        const SizedBox(height: 24),
                        _Label(l10n.welcomeCity),
                        const SizedBox(height: 10),
                        for (final city in supportedCities) ...[
                          ChoiceTile(
                            title: city.localizedName(l10n),
                            leading: Icon(LucideIcons.mapPin, color: c.brand),
                            selected: _city == city,
                            onTap: () => setState(() => _city = city),
                          ),
                          const SizedBox(height: 10),
                        ],
                        Text(l10n.welcomeCityHint, style: QType.caption.copyWith(color: c.inkMuted)),
                        const Spacer(),
                        const SizedBox(height: 24),
                        FilledButton(
                          onPressed: ready ? () => _finish() : null,
                          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
                          child: Text(_city == null ? l10n.welcomeChooseCity : l10n.welcomeStart),
                        ),
                        const SizedBox(height: 6),
                        TextButton(
                          onPressed: ready ? () => _finish(then: '/login') : null,
                          child: Text(l10n.welcomeHaveAccount),
                        ),
                      ],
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
