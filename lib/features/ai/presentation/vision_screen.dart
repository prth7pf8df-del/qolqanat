import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/network/api_client.dart';
import '../../../ds/components.dart';
import '../../../ds/tokens.dart';
import '../../../l10n/l10n.dart';
import '../data/ai_repository.dart';
import 'ai_widgets.dart';
import 'price_estimate_screen.dart' show PriceEstimateResult;
import '../../catalog/data/catalog_repository.dart';
import '../../location/data/location_controller.dart';

class VisionScreen extends ConsumerStatefulWidget {
  const VisionScreen({super.key});
  @override
  ConsumerState<VisionScreen> createState() => _VisionScreenState();
}

class _VisionScreenState extends ConsumerState<VisionScreen> {
  final _text = TextEditingController();
  final _resultKey = GlobalKey();
  XFile? _image;
  bool _loading = false;
  Map<String, dynamic>? _result;
  List<dynamic> _providers = [];
  Map<String, dynamic>? _estimate;
  bool _estimating = false;
  String? _error;
  String? _estimateError;
  int? _conversationId;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _pick(ImageSource source) async {
    final file = await ImagePicker().pickImage(
      source: source,
      imageQuality: 80,
    );
    if (file != null) setState(() => _image = file);
  }

  Future<void> _analyze() async {
    if (_image == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.choosePhotoFirst)));
      return;
    }
    final lang = Localizations.localeOf(context).languageCode;
    setState(() {
      _loading = true;
      _result = null;
      _providers = [];
      _estimate = null;
      _error = null;
    });
    try {
      final res = await ref
          .read(aiRepositoryProvider)
          .analyzeImage(
            filePath: _image!.path,
            text: _text.text.trim(),
            language: lang,
            city: ref.read(locationControllerProvider).city.apiName,
          );
      setState(() {
        _result = (res['analysis'] as Map?)?.cast<String, dynamic>();
        _providers = (res['matched_providers'] as List? ?? []);
        _conversationId = res['conversation_id'] as int?;
      });
      ref.invalidate(aiConversationsProvider);
      // Problem, price and pros in one go: the estimate starts right away.
      unawaited(_estimatePrice());
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final ctx = _resultKey.currentContext;
        if (ctx != null)
          Scrollable.ensureVisible(
            ctx,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
      });
    } catch (e) {
      if (mounted) setState(() => _error = aiErrorText(context, e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _estimatePrice() async {
    final r = _result;
    if (r == null) return;
    setState(() {
      _estimating = true;
      _estimateError = null;
    });
    try {
      final slug = '${r['recommended_category_slug'] ?? ''}';
      int? categoryId;
      if (slug.isNotEmpty) {
        final cats = await ref.read(categoriesProvider.future);
        categoryId = cats.where((c) => c.slug == slug).firstOrNull?.id;
      }
      final description = [
        '${r['detected_object'] ?? ''}',
        '${r['possible_problem'] ?? ''}',
        _text.text.trim(),
      ].where((e) => e.trim().isNotEmpty).join('. ');
      final res = await ref.read(aiRepositoryProvider).createPriceEstimate({
        'category_id': ?categoryId,
        'description': description,
        'region': ref.read(locationControllerProvider).city.apiName,
        'conversation_id': ?_conversationId,
      });
      if (mounted) setState(() => _estimate = res);
      ref.invalidate(aiConversationsProvider);
    } catch (e) {
      if (mounted) setState(() => _estimateError = friendlyApiError(e));
    } finally {
      if (mounted) setState(() => _estimating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = QColors.light;
    final r = _result;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.photoProblemAnalysis)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(QSpace.page, 12, QSpace.page, 24),
        children: [
          Text(l10n.uploadProblemPhoto, style: QType.titleL),
          const SizedBox(height: 6),
          Text(l10n.visionIntro, style: QType.body.copyWith(color: c.inkMuted)),
          const SizedBox(height: 18),
          // Photo area
          ClipRRect(
            borderRadius: BorderRadius.circular(QRadius.lg),
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: _image != null
                  ? Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.file(File(_image!.path), fit: BoxFit.cover),
                        Positioned(
                          right: 10,
                          top: 10,
                          child: QGlassButton(
                            icon: LucideIcons.x,
                            tooltip: l10n.cancel,
                            onPressed: () => setState(() {
                              _image = null;
                              _result = null;
                              _providers = [];
                            }),
                          ),
                        ),
                      ],
                    )
                  : Material(
                      color: c.brandTint,
                      child: InkWell(
                        onTap: () => _pick(ImageSource.camera),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                color: c.surface0,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                LucideIcons.camera,
                                size: 28,
                                color: c.brand,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              l10n.camera,
                              style: QType.titleS.copyWith(color: c.forest),
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pick(ImageSource.camera),
                  icon: const Icon(LucideIcons.camera, size: 18),
                  label: Text(l10n.camera),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pick(ImageSource.gallery),
                  icon: const Icon(LucideIcons.images, size: 18),
                  label: Text(l10n.gallery),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _text,
            minLines: 2,
            maxLines: 4,
            decoration: InputDecoration(
              labelText: l10n.descriptionOptional,
              hintText: l10n.visionDescriptionHint,
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _loading ? null : _analyze,
            icon: _loading
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(LucideIcons.sparkles, size: 18),
            label: Text(l10n.analyze),
          ),
          if (_error != null) ...[
            const SizedBox(height: 16),
            AiErrorBox(message: _error!),
          ],
          if (r != null) ...[
            const SizedBox(height: 24),
            _VisionResult(key: _resultKey, r: r),
            const SizedBox(height: 16),
            Text(l10n.approxPrice, style: QType.titleM),
            const SizedBox(height: 10),
            if (_estimate != null)
              PriceEstimateResult(result: _estimate!)
            else if (_estimating)
              Row(children: [
                const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                const SizedBox(width: 10),
                Text(l10n.priceCalculating, style: QType.body.copyWith(color: c.inkMuted)),
              ])
            else ...[
              if (_estimateError != null) ...[
                AiErrorBox(message: _estimateError!),
                const SizedBox(height: 10),
              ],
              OutlinedButton.icon(
                onPressed: _estimatePrice,
                icon: const Icon(LucideIcons.calculator, size: 18),
                label: Text(l10n.priceByPhoto),
              ),
            ],
            if (_providers.isNotEmpty) ...[
              const SizedBox(height: 20),
              Text(l10n.matchingPros, style: QType.titleM),
              const SizedBox(height: 10),
              for (final p in _providers)
                AiProRow(data: (p as Map).cast<String, dynamic>()),
            ],
          ],
        ],
      ),
    );
  }
}

class _VisionResult extends StatelessWidget {
  const _VisionResult({super.key, required this.r});
  final Map<String, dynamic> r;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = QColors.light;
    final confidence = ((double.tryParse('${r['confidence'] ?? 0}') ?? 0) * 100)
        .round();
    final urgent =
        '${r['urgency'] ?? ''}' == 'emergency' ||
        '${r['urgency'] ?? ''}' == 'high';
    final cat = '${r['recommended_category'] ?? ''}';
    final slug = '${r['recommended_category_slug'] ?? ''}';

    Widget row(String label, dynamic value) {
      final v = (value ?? '').toString();
      if (v.isEmpty) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: QType.caption.copyWith(color: c.inkMuted)),
            const SizedBox(height: 2),
            Text(v, style: QType.bodyL),
          ],
        ),
      );
    }

    return QCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(l10n.analysisResult, style: QType.titleM)),
              QBadge(
                label: '${l10n.confidence} $confidence%',
                kind: QBadgeKind.neutral,
                icon: LucideIcons.gauge,
              ),
            ],
          ),
          const SizedBox(height: 14),
          row(l10n.detectedObject, r['detected_object']),
          row(l10n.possibleProblem, r['possible_problem']),
          row(l10n.category, cat),
          if ('${r['urgency'] ?? ''}'.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: QBadge(
                label: '${l10n.urgency}: ${switch ('${r['urgency']}') { 'low' => l10n.urgencyLow, 'normal' => l10n.urgencyNormal, 'high' => l10n.urgencyHigh, 'emergency' => l10n.urgencyEmergency, _ => '${r['urgency']}' }}',
                kind: urgent ? QBadgeKind.danger : QBadgeKind.success,
                icon: urgent
                    ? LucideIcons.triangleAlert
                    : LucideIcons.circleCheck,
              ),
            ),
          AiPoints(
            title: l10n.possibleCauses,
            items: (r['possible_causes'] as List?) ?? const [],
            icon: LucideIcons.dot,
          ),
          if (((r['possible_causes'] as List?) ?? const []).isNotEmpty)
            const SizedBox(height: 12),
          AiPoints(
            title: l10n.safeFirstActions,
            items: (r['safe_initial_actions'] as List?) ?? const [],
          ),
          if (slug.isNotEmpty) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => context.push(
                  '/category/$slug?name=${Uri.encodeComponent(cat)}',
                ),
                icon: const Icon(LucideIcons.search, size: 18),
                label: Text(l10n.findServiceInCategory),
              ),
            ),
          ],
          if ('${r['disclaimer'] ?? ''}'.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              '${r['disclaimer']}',
              style: QType.caption.copyWith(color: c.inkSubtle),
            ),
          ],
        ],
      ),
    );
  }
}
