import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../core/widgets/chip_selector.dart';
import 'forum_provider.dart';

const _formats = ['Texte', 'Photo', 'Audio'];
const _tags = ['Commerce', 'Mariage', 'Bien-être', 'Santé', 'Baptême', 'Autre'];

Future<void> showCreatePostSheet(BuildContext context, WidgetRef ref) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (_) => const _CreatePostSheet(),
  );
}

class _CreatePostSheet extends ConsumerStatefulWidget {
  const _CreatePostSheet();

  @override
  ConsumerState<_CreatePostSheet> createState() => _CreatePostSheetState();
}

class _CreatePostSheetState extends ConsumerState<_CreatePostSheet> {
  final _titleController = TextEditingController();
  String _format = _formats.first;
  String? _tag;
  bool _submitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _submitting = true);
    try {
      await ref.read(forumControllerProvider).createPost(
            title: _titleController.text.trim(),
            tag: _tag!,
            format: _format,
          );
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Publication envoyée — visible après vérification par un coach'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(AppTheme.errorSnackBar('Échec de la publication : $e'));
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  bool get _canSubmit => _titleController.text.trim().isNotEmpty && _tag != null && !_submitting;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(24, 20, 24, MediaQuery.of(context).viewInsets.bottom + 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Partager une expérience', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          Text('Format', style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 8),
          ChipSelector(
            options: _formats,
            selected: _format,
            onSelected: (v) => setState(() => _format = v),
          ),
          if (_format != 'Texte') ...[
            const SizedBox(height: 8),
            Text(
              _format == 'Photo'
                  ? 'La prise de photo sera ajoutée dans une prochaine version — on enregistre le sujet pour le moment'
                  : "L'enregistrement audio sera ajouté dans une prochaine version — on enregistre le sujet pour le moment",
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: 16),
          TextField(
            controller: _titleController,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(labelText: 'De quoi voulez-vous parler ?'),
            maxLines: 2,
          ),
          const SizedBox(height: 16),
          Text('Sujet', style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 8),
          ChipSelector(
            options: _tags,
            selected: _tag,
            onSelected: (v) => setState(() => _tag = v),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _canSubmit ? _submit : null,
            child: _submitting
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Text('Publier'),
          ),
        ],
      ),
    );
  }
}
