import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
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
  bool _loading = false;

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
        ],
      ),
      bottomNavigationBar: QActionBar(
        child: FilledButton(
          onPressed: _loading ? null : _submit,
          child: _loading
              ? const SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(context.l10n.reviewSubmit),
        ),
      ),
    );
  }
}
