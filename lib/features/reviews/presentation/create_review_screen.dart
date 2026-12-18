import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../data/reviews_repository.dart';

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
        ).showSnackBar(const SnackBar(content: Text('Спасибо за отзыв!')));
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
      appBar: AppBar(title: const Text('Оставить отзыв')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Как прошёл заказ?',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          const Text(
            'Ваша оценка поможет другим клиентам выбрать специалиста.',
            style: TextStyle(color: AppColors.muted),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              5,
              (i) => IconButton(
                onPressed: () => setState(() => _rating = i + 1),
                icon: Icon(
                  i < _rating ? Icons.star_rounded : Icons.star_border_rounded,
                  color: AppColors.accent,
                  size: 40,
                ),
              ),
            ),
          ),
          Center(
            child: Text(
              '$_rating из 5',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _text,
            maxLines: 5,
            decoration: const InputDecoration(
              labelText: 'Комментарий (необязательно)',
              alignLabelWithHint: true,
              hintText: 'Что понравилось или что можно улучшить?',
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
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
                : const Text('Отправить отзыв'),
          ),
        ],
      ),
    );
  }
}
