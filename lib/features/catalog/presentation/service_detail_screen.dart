import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_client.dart';
import '../../../core/widgets/common_widgets.dart' show formatPrice, priceUnitLabel;
import '../../../ds/components.dart';
import '../../../ds/marketplace.dart';
import '../../../ds/photo_header.dart';
import '../../../ds/tokens.dart';
import '../../../l10n/l10n.dart';
import '../../location/data/location_controller.dart';
import '../../providers/data/providers_repository.dart';
import '../data/catalog_repository.dart';
import '../../home/presentation/app_shell.dart';

const _c = QColors.light;

class ServiceDetailScreen extends ConsumerStatefulWidget {
  const ServiceDetailScreen({super.key, required this.serviceId});

  final int serviceId;

  @override
  ConsumerState<ServiceDetailScreen> createState() => _ServiceDetailScreenState();
}

class _ServiceDetailScreenState extends ConsumerState<ServiceDetailScreen> {
  final _prosKey = GlobalKey();
  int get serviceId => widget.serviceId;

  @override
  Widget build(BuildContext context) {
    final serviceAsync = ref.watch(serviceDetailProvider(serviceId));
    final l10n = context.l10n;
    final location = ref.watch(locationControllerProvider);
    final query = ProviderQuery({'service': '$serviceId', ...location.toProviderParams()});
    final providersAsync = ref.watch(providersListProvider(query));

    final hasPros = providersAsync.valueOrNull?.any((p) => p.services.any((s) => s.serviceId == serviceId && s.isActive)) ?? false;
    return Scaffold(
      backgroundColor: _c.surface50,
      bottomNavigationBar: serviceAsync.hasValue
          ? QActionBar(
              child: FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                onPressed: hasPros
                    ? () {
                        final ctx = _prosKey.currentContext;
                        if (ctx != null) {
                          Scrollable.ensureVisible(ctx, duration: QMotion.of(context, QMotion.page), curve: QMotion.enter);
                        }
                      }
                    : () {
                        ref.read(shellTabProvider.notifier).state = ShellTab.search;
                        context.go('/home');
                      },
                child: Text(hasPros ? l10n.choosePro : l10n.findOtherPros),
              ),
            )
          : null,
      body: serviceAsync.when(
        loading: () => Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator())),
        error: (error, _) => Scaffold(
          appBar: AppBar(),
          body: QMessage(
            tone: QBadgeKind.danger,
            icon: LucideIcons.wifiOff,
            title: friendlyApiError(error),
            action: l10n.retry,
            onAction: () => ref.invalidate(serviceDetailProvider(serviceId)),
          ),
        ),
        data: (service) {
          final lang = Localizations.localeOf(context).languageCode;
          final name = service.localizedName(lang);
          final description = service.localizedDescription(lang).trim();
          final category = ref
                  .watch(categoriesProvider)
                  .valueOrNull
                  ?.where((c) => c.id == service.categoryId)
                  .firstOrNull
                  ?.localizedName(lang) ??
              service.categoryName;
          final hasPrice = service.pricingType == 'fixed' && service.basePrice > 0;
          return CustomScrollView(
            slivers: [
              PhotoSliverHeader(
                title: name,
                subtitle: category.toLowerCase() != name.toLowerCase() ? category : null,
                photo: servicePhoto(service),
                expandedHeight: 300,
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(QSpace.page, 18, QSpace.page, 0),
                sliver: SliverList.list(
                  children: [
                    QCard(
                      padding: const EdgeInsets.all(18),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(l10n.price, style: QType.caption.copyWith(color: _c.inkMuted)),
                                const SizedBox(height: 4),
                                Text(
                                  hasPrice ? l10n.priceFrom(formatPrice(service.basePrice)) : l10n.priceOnRequest,
                                  style: QType.titleL.copyWith(color: _c.forest),
                                ),
                                if (hasPrice)
                                  Text(priceUnitLabel(l10n, service.priceUnit), style: QType.caption.copyWith(color: _c.inkMuted)),
                              ],
                            ),
                          ),
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(color: _c.brandTint, shape: BoxShape.circle),
                            child: Icon(LucideIcons.banknote, color: _c.brand),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(l10n.aboutService, style: QType.titleM),
                    const SizedBox(height: 8),
                    Text(
                      description.isEmpty ? l10n.serviceNoDescription : description,
                      style: QType.bodyL.copyWith(color: _c.inkMuted),
                    ),
                    const SizedBox(height: 24),
                    Text(l10n.howItWorks, style: QType.titleM),
                    const SizedBox(height: 12),
                    _Step(n: 1, text: l10n.step1),
                    _Step(n: 2, text: l10n.step2),
                    _Step(n: 3, text: l10n.step3, last: true),
                  ],
                ),
              ),
              SliverToBoxAdapter(child: QSectionHeader(key: _prosKey, title: l10n.prosForService, subtitle: location.label(l10n))),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: QSpace.page),
                sliver: providersAsync.when(
                  loading: () => SliverList.separated(
                    itemCount: 2,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, _) => const ProCardSkeleton(),
                  ),
                  error: (error, _) => SliverToBoxAdapter(
                    child: InlineRetry(message: friendlyApiError(error), onRetry: () => ref.invalidate(providersListProvider(query))),
                  ),
                  data: (providers) {
                    final matching = providers
                        .where((p) => p.services.any((s) => s.serviceId == serviceId && s.isActive))
                        .toList();
                    if (matching.isEmpty) {
                      return SliverToBoxAdapter(
                        child: QMessage(
                          compact: true,
                          icon: LucideIcons.userSearch,
                          title: l10n.prosEmptyTitle,
                          message: l10n.prosEmptyService,
                          action: l10n.changeLocation,
                          onAction: () => context.push('/address-select'),
                        ),
                      );
                    }
                    return SliverList.separated(
                      itemCount: matching.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, i) => ProCard(
                        provider: matching[i],
                        onTap: () => context.push('/provider/${matching[i].id}'),
                      ),
                    );
                  },
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(QSpace.page, 16, QSpace.page, 32 + MediaQuery.paddingOf(context).bottom),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(LucideIcons.info, size: 16, color: _c.inkSubtle),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(l10n.servicePriceDisclaimer, style: QType.caption.copyWith(color: _c.inkMuted, height: 1.4)),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.n, required this.text, this.last = false});
  final int n;
  final String text;
  final bool last;
  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Column(
          children: [
            Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: _c.forest, shape: BoxShape.circle),
              child: Text('$n', style: QType.label.copyWith(color: Colors.white, fontSize: 13)),
            ),
            if (!last) Expanded(child: Container(width: 2, color: _c.line)),
          ],
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(top: 4, bottom: last ? 0 : 18),
            child: Text(text, style: QType.body.copyWith(color: _c.ink)),
          ),
        ),
      ],
    ),
  );
}
