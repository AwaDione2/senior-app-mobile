import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api_client.dart';
import '../../core/category_images.dart';
import '../../core/chip_icons.dart';
import '../../core/chip_subtitles.dart';
import '../../core/theme.dart';
import '../../core/widgets/interest_card_grid.dart';
import '../../core/widgets/multi_chip_selector.dart';
import '../auth/auth_provider.dart';
import '../onboarding/profile_provider.dart';
import 'interests_provider.dart';

/// Maquette : Ecran2b-Interets.dc.html ("2b · Centres d'intérêt", étape 2 sur 2).
class InterestsScreen extends ConsumerStatefulWidget {
  const InterestsScreen({super.key});

  @override
  ConsumerState<InterestsScreen> createState() => _InterestsScreenState();
}

class _InterestsScreenState extends ConsumerState<InterestsScreen> {
  final _scrollController = ScrollController();
  bool _saving = false;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // Everything is created HERE, in order — not before: the account
  // (register), then the profile (étape 1's fields), then these
  // interests. Nothing exists server-side until this succeeds, which is
  // exactly why every earlier "retour" in the wizard is free of
  // conflicts — see the notes on SignupCredentials and on Profil's
  // missing back button.
  Future<void> _submit() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final creds = ref.read(signupCredentialsProvider);
      await ref
          .read(authControllerProvider.notifier)
          .register(phone: creds.phone, pin: creds.pin);
      final authState = ref.read(authControllerProvider);
      if (authState.hasError) throw authState.error!;

      await ref.read(profileFormProvider.notifier).save();
      await ref.read(interestsSelectionProvider.notifier).save();
      if (mounted) context.go('/home');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(AppTheme.errorSnackBar(userMessageFor(e)));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(interestsCatalogProvider);
    final selection = ref.watch(interestsSelectionProvider);
    final controller = ref.read(interestsSelectionProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: catalog.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(
            child: Text('Impossible de charger les centres d\'intérêt : $e'),
          ),
          // Same fix as Profil: a slow swipe starting on a chip reads as a
          // tap, not a scroll — give a visible, always draggable scrollbar
          // as a reliable alternative to finding empty space to swipe from.
          data: (catalog) => Scrollbar(
            controller: _scrollController,
            thumbVisibility: true,
            interactive: true,
            child: SingleChildScrollView(
              controller: _scrollController,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () => context.go('/onboarding/profile'),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'ÉTAPE 2 SUR 2',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Ce qui vous intéresse',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Votre fil sera construit autour de ces choix',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    "CENTRES D'INTÉRÊT",
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 10),
                  InterestCardGrid(
                    options: catalog['interests']!,
                    selected: selection.interests,
                    onToggle: controller.toggleInterest,
                    iconFor: chipIconFor,
                    imageFor: categoryTileImageUrl,
                    subtitleFor: chipSubtitleFor,
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'SUJETS À DÉBATTRE',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 10),
                  MultiChipSelector(
                    options: catalog['topics']!,
                    selected: selection.topics,
                    onToggle: controller.toggleTopic,
                    iconFor: chipIconFor,
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed:
                        (!_saving &&
                            (selection.interests.isNotEmpty ||
                                selection.topics.isNotEmpty))
                        ? _submit
                        : null,
                    child: _saving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Créer mon compte'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
