import 'dart:io';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../data/ai_repository.dart';
import '../../../l10n/l10n.dart';

class VisionScreen extends ConsumerStatefulWidget {
  const VisionScreen({super.key});
  @override
  ConsumerState<VisionScreen> createState() => _VisionScreenState();
}

class _VisionScreenState extends ConsumerState<VisionScreen> {
  final _text = TextEditingController();
  XFile? _image;
  bool _loading = false;
  Map<String, dynamic>? _result;
  List<dynamic> _providers = [];

  @override
  void dispose() { _text.dispose(); super.dispose(); }

  Future<void> _pick(ImageSource source) async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: source, imageQuality: 80);
    if (file != null) setState(() => _image = file);
  }

  Future<void> _analyze() async {
    if (_image == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.choosePhotoFirst)));
      return;
    }
    setState(() { _loading = true; _result = null; _providers = []; });
    try {
      final res = await ref.read(aiRepositoryProvider).analyzeImage(filePath: _image!.path, text: _text.text.trim(), language: 'ru');
      setState(() {
        _result = (res['analysis'] as Map?)?.cast<String, dynamic>();
        _providers = (res['matched_providers'] as List? ?? []);
      });
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(friendlyApiError(e))));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = _result;
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.photoProblemAnalysis)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(context.l10n.uploadProblemPhoto, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text(context.l10n.visionIntro, style: const TextStyle(color: AppColors.muted)),
          const SizedBox(height: 16),
          if (_image != null)
            ClipRRect(borderRadius: BorderRadius.circular(14), child: Image.file(File(_image!.path), height: 220, fit: BoxFit.cover)),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: OutlinedButton.icon(onPressed: () => _pick(ImageSource.camera), icon: const Icon(LucideIcons.camera), label: Text(context.l10n.camera))),
            const SizedBox(width: 10),
            Expanded(child: OutlinedButton.icon(onPressed: () => _pick(ImageSource.gallery), icon: const Icon(LucideIcons.images), label: Text(context.l10n.gallery))),
          ]),
          const SizedBox(height: 14),
          TextField(controller: _text, maxLines: 3, decoration: InputDecoration(labelText: context.l10n.descriptionOptional, hintText: context.l10n.visionDescriptionHint)),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: _loading ? null : _analyze, child: _loading ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : Text(context.l10n.analyze)),
          const SizedBox(height: 20),
          if (r != null) ...[
            Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(context.l10n.analysisResult, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              _row(context.l10n.detectedObject, r['detected_object']),
              _row(context.l10n.possibleProblem, r['possible_problem']),
              _row(context.l10n.category, r['recommended_category']),
              if ((r['recommended_category_slug'] ?? '').toString().isNotEmpty)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => context.push(
                      '/category/${r['recommended_category_slug']}?name=${Uri.encodeComponent(r['recommended_category']?.toString() ?? '')}',
                    ),
                    icon: const Icon(LucideIcons.search),
                    label: Text(context.l10n.findServiceInCategory),
                  ),
                ),
              _row(context.l10n.urgency, r['urgency']),
              _row(context.l10n.confidence, '${((r['confidence'] ?? 0) * 100).round()}%'),
              if ((r['possible_causes'] as List?)?.isNotEmpty == true) ...[
                const SizedBox(height: 8), Text(context.l10n.possibleCauses, style: const TextStyle(fontWeight: FontWeight.w600)),
                ...((r['possible_causes'] as List).map((e) => Text('• $e', style: const TextStyle(color: AppColors.muted)))),
              ],
              if ((r['safe_initial_actions'] as List?)?.isNotEmpty == true) ...[
                const SizedBox(height: 8), Text(context.l10n.safeFirstActions, style: const TextStyle(fontWeight: FontWeight.w600)),
                ...((r['safe_initial_actions'] as List).map((e) => Text('• $e', style: const TextStyle(color: AppColors.muted)))),
              ],
              if ((r['disclaimer'] ?? '').toString().isNotEmpty) Padding(padding: const EdgeInsets.only(top: 10), child: Text(r['disclaimer'].toString(), style: const TextStyle(fontSize: 12, color: AppColors.muted))),
            ]))),
            const SizedBox(height: 12),
            if (_providers.isNotEmpty) ...[
              Text(context.l10n.matchingPros, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              ..._providers.map((p) {
                final m = (p as Map).cast<String, dynamic>();
                return Card(margin: const EdgeInsets.only(bottom: 8), child: ListTile(
                  title: Text(m['display_name'] ?? ''),
                  subtitle: Text('⭐ ${m['rating_avg'] ?? 0} • ${m['city'] ?? ''}'),
                  trailing: const Icon(LucideIcons.chevronRight),
                  onTap: () => context.push('/provider/${m['id']}'),
                ));
              }),
            ],
          ],
        ],
      ),
    );
  }

  Widget _row(String label, dynamic value) {
    final v = (value ?? '').toString();
    if (v.isEmpty) return const SizedBox.shrink();
    return Padding(padding: const EdgeInsets.only(bottom: 6), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [SizedBox(width: 120, child: Text(label, style: const TextStyle(color: AppColors.muted))), Expanded(child: Text(v))]));
  }
}
