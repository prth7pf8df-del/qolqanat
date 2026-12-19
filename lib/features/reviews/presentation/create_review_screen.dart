import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/network/api_client.dart';
import '../../../ds/components.dart';
import '../../../ds/tokens.dart';
import '../data/reviews_repository.dart';
import '../../../l10n/l10n.dart';

class CreateReviewScreen extends ConsumerStatefulWidget {
  final int orderId;
  final int providerId;
  const CreateReviewScreen({
    super.key,
    required this.orderId,
    required this.providerId,
  });
  @override
  ConsumerState<CreateReviewScreen> createState() => _CreateReviewScreenState();
}

class _CreateReviewScreenState extends ConsumerState<CreateReviewScreen> {
  int _rating = 5;
  final _text = TextEditingController();
  final List<XFile> _before = [];
  final List<XFile> _after = [];
  bool _loading = false;

  Future<void> _pick(List<XFile> into) async {
    final room = ReviewsRepository.maxPhotosPerKind - into.length;
    if (room <= 0) return;
    final picked = await ImagePicker().pickMultiImage(imageQuality: 80, maxWidth: 2000);
    if (picked.isNotEmpty && mounted) setState(() => into.addAll(picked.take(room)));
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _loading = true);
    try {
      await ref
          .read(reviewsRepositoryProvider)
          .create(
            orderId: widget.orderId,
            rating: _rating,
            text: _text.text.trim(),
            beforePhotoPaths: _before.map((p) => p.path).toList(),
            afterPhotoPaths: _after.map((p) => p.path).toList(),
          );
      ref.invalidate(providerReviewsProvider(widget.providerId));
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.reviewThanks)));
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(friendlyApiError(e))));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.leaveReview)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(QSpace.page, 16, QSpace.page, 24),
        children: [
          Text(context.l10n.reviewHowWasIt, style: QType.titleL),
          const SizedBox(height: 8),
          Text(
            context.l10n.reviewHelpsOthers,
            style: QType.body.copyWith(color: QColors.light.inkMuted),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              5,
              (i) => IconButton(
                tooltip: context.l10n.ratingOutOf5(i + 1),
                onPressed: () => setState(() => _rating = i + 1),
                icon: Icon(
                  i < _rating ? Icons.star_rounded : Icons.star_border_rounded,
                  color: i < _rating
                      ? QColors.light.star
                      : QColors.light.inkSubtle,
                  size: 44,
                ),
              ),
            ),
          ),
          Center(
            child: Text(
              [
                context.l10n.rate1,
                context.l10n.rate2,
                context.l10n.rate3,
                context.l10n.rate4,
                context.l10n.rate5,
              ][_rating - 1],
              style: QType.titleM,
            ),
          ),
          Center(
            child: Text(
              context.l10n.ratingOutOf5(_rating),
              style: QType.caption.copyWith(color: QColors.light.inkMuted),
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _text,
            minLines: 4,
            maxLines: 8,
            decoration: InputDecoration(
              labelText: context.l10n.commentOptional,
              alignLabelWithHint: true,
              hintText: context.l10n.reviewCommentHint,
            ),
          ),
          const SizedBox(height: 24),
          Text(context.l10n.reviewPhotosTitle, style: QType.titleM),
          const SizedBox(height: 4),
          Text(
            context.l10n.reviewPhotosHint,
            style: QType.caption.copyWith(color: QColors.light.inkMuted),
          ),
          const SizedBox(height: 12),
          _PhotoRow(
            label: context.l10n.photoBefore,
            photos: _before,
            onAdd: _loading ? null : () => _pick(_before),
            onRemove: (i) => setState(() => _before.removeAt(i)),
          ),
          const SizedBox(height: 12),
          _PhotoRow(
            label: context.l10n.photoAfter,
            photos: _after,
            onAdd: _loading ? null : () => _pick(_after),
            onRemove: (i) => setState(() => _after.removeAt(i)),
          ),
        ],
      ),
      bottomNavigationBar: QActionBar(
        child: FilledButton(
          onPressed: _loading ? null : _submit,
          child: _loading
              ? const SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(context.l10n.reviewSubmit),
        ),
      ),
    );
  }
}

/// One labelled strip of picked photos ("Before" or "After") with an add tile.
class _PhotoRow extends StatelessWidget {
  const _PhotoRow({required this.label, required this.photos, required this.onAdd, required this.onRemove});
  final String label;
  final List<XFile> photos;
  final VoidCallback? onAdd;
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) {
    final c = QColors.light;
    final full = photos.length >= ReviewsRepository.maxPhotosPerKind;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label · ${photos.length}/${ReviewsRepository.maxPhotosPerKind}', style: QType.label),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (var i = 0; i < photos.length; i++)
              Stack(
                clipBehavior: Clip.none,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(QRadius.sm),
                    child: Image.file(File(photos[i].path), width: 76, height: 76, fit: BoxFit.cover),
                  ),
                  Positioned(
                    right: -10,
                    top: -10,
                    child: IconButton(
                      tooltip: context.l10n.deletePhoto,
                      onPressed: () => onRemove(i),
                      icon: Icon(LucideIcons.circleX, size: 20, color: c.danger),
                    ),
                  ),
                ],
              ),
            if (!full)
              Semantics(
                button: true,
                label: '${context.l10n.add}: $label',
                child: InkWell(
                  onTap: onAdd,
                  borderRadius: BorderRadius.circular(QRadius.sm),
                  child: Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      color: c.brandTint,
                      borderRadius: BorderRadius.circular(QRadius.sm),
                    ),
                    child: Icon(LucideIcons.imagePlus, color: c.brand),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
