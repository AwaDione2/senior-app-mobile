import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../core/widgets/chip_selector.dart';
import 'profile_provider.dart';

const _countries = ['Sénégal', "Côte d'Ivoire", 'France', 'Autre'];
const _regions = ['Dakar', 'Thiès', 'Saint-Louis', 'Ziguinchor', 'Autre'];
const _ageRanges = ['60–69', '70–79', '80–89', '90 ans et +'];
const _educationLevels = ['Primaire', 'Secondaire', 'Supérieur', 'Autre'];
// Optionnel, jamais requis — sert uniquement à choisir quelle lecture
// spirituelle (Coran ou Bible) proposer dans "Comment bien passer sa
// journée", jamais à montrer les deux par défaut (2026-12).
const _spiritualPractices = ['Islam', 'Christianisme', 'Pas de préférence'];
const _professions = [
  'Éducation',
  'Santé',
  'Juriste',
  'Commerce',
  'Fonctionnaire',
  'Agent administratif',
  'Technicien',
  'Entrepreneuriat',
  'Artisanat',
  'Autre',
];

/// Maquette : Ecran2-Profil.dc.html ("2 · Profil — vous", étape 1 sur 2).
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

/// "Ibrahima Fall" → "Ibrahima F." — a sensible default pseudo so this
/// audience doesn't have to invent a handle from scratch (see profile
/// screen's decision note: only the username is ever shown to other
/// members).
String _suggestUsername(String fullName) {
  final parts = fullName
      .trim()
      .split(RegExp(r'\s+'))
      .where((p) => p.isNotEmpty)
      .toList();
  if (parts.isEmpty) return '';
  if (parts.length == 1) return parts.first;
  return '${parts.first} ${parts.last[0].toUpperCase()}.';
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  late final TextEditingController _fullNameController;
  late final TextEditingController _usernameController;
  late final TextEditingController _localiteController;
  late final TextEditingController _countryOtherController;
  late final TextEditingController _regionOtherController;
  late final TextEditingController _educationOtherController;
  late final TextEditingController _professionOtherController;
  final _scrollController = ScrollController();
  // Already set from a previous visit (came back via "retour") → a fullName
  // edit now must not silently overwrite it with a fresh suggestion.
  late bool _usernameEditedManually;

  @override
  void initState() {
    super.initState();
    // Read-only — just pre-filling text fields from state that already
    // exists (e.g. after tapping "retour" from Centres d'intérêt and
    // coming back here); never call a notifier's setters in initState.
    final existing = ref.read(profileFormProvider);
    _fullNameController = TextEditingController(text: existing.fullName);
    _usernameController = TextEditingController(text: existing.username);
    _localiteController = TextEditingController(
      text: existing.locality.isNotEmpty ? existing.locality : 'Médina, Dakar',
    );
    _countryOtherController = TextEditingController(text: existing.countryOther);
    _regionOtherController = TextEditingController(text: existing.regionOther);
    _educationOtherController = TextEditingController(text: existing.educationOther);
    _professionOtherController = TextEditingController(text: existing.professionOther);
    _usernameEditedManually = existing.username.isNotEmpty;
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _usernameController.dispose();
    _localiteController.dispose();
    _countryOtherController.dispose();
    _regionOtherController.dispose();
    _educationOtherController.dispose();
    _professionOtherController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onFullNameChanged(String v) {
    ref.read(profileFormProvider.notifier).setFullName(v);
    if (!_usernameEditedManually) {
      final suggestion = _suggestUsername(v);
      _usernameController.text = suggestion;
      ref.read(profileFormProvider.notifier).setUsername(suggestion);
    }
  }

  void _onUsernameChanged(String v) {
    _usernameEditedManually = true;
    ref.read(profileFormProvider.notifier).setUsername(v);
  }

  // No API call here — nothing exists server-side yet. The account and
  // the whole profile are only created at the very end, on Centres
  // d'intérêt's "Créer mon compte" (see SignupCredentials for why).
  // This just validates and moves to the next step of the wizard.
  void _submit() {
    context.go('/onboarding/interests');
  }

  @override
  Widget build(BuildContext context) {
    final form = ref.watch(profileFormProvider);
    final controller = ref.read(profileFormProvider.notifier);

    return Scaffold(
      body: SafeArea(
        // A slow swipe that starts on a chip or field reads as a tap, not a
        // scroll — a real problem for less precise touch. A visible, always
        // draggable scrollbar gives a reliable way to move the page besides
        // finding empty space to swipe from.
        child: Scrollbar(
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
                    // Safe now: /auth/register only runs at the very end
                    // (Centres d'intérêt), so nothing exists server-side
                    // yet here — going back to change the phone/PIN never
                    // conflicts with anything.
                    IconButton(
                      icon: const Icon(Icons.arrow_back),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: () => context.go('/register'),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'ÉTAPE 1 SUR 2',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Parlez-nous de vous',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _fullNameController,
                  decoration: const InputDecoration(labelText: 'Nom complet'),
                  onChanged: _onFullNameChanged,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _usernameController,
                  decoration: const InputDecoration(
                    labelText: "Nom d'utilisateur",
                  ),
                  onChanged: _onUsernameChanged,
                ),
                const SizedBox(height: 6),
                Text(
                  'Seul ce nom sera visible par les autres membres, jamais votre nom complet',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: form.country,
                        decoration: const InputDecoration(labelText: 'Pays'),
                        items: _countries
                            .map(
                              (c) => DropdownMenuItem(value: c, child: Text(c)),
                            )
                            .toList(),
                        onChanged: (v) =>
                            v != null ? controller.setCountry(v) : null,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: form.region,
                        decoration: const InputDecoration(labelText: 'Région'),
                        items: _regions
                            .map(
                              (r) => DropdownMenuItem(value: r, child: Text(r)),
                            )
                            .toList(),
                        onChanged: (v) =>
                            v != null ? controller.setRegion(v) : null,
                      ),
                    ),
                  ],
                ),
                if (form.country == 'Autre') ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: _countryOtherController,
                    decoration: const InputDecoration(labelText: 'Précisez le pays'),
                    onChanged: controller.setCountryOther,
                  ),
                ],
                if (form.region == 'Autre') ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: _regionOtherController,
                    decoration: const InputDecoration(labelText: 'Précisez la région'),
                    onChanged: controller.setRegionOther,
                  ),
                ],
                const SizedBox(height: 12),
                TextField(
                  controller: _localiteController,
                  decoration: const InputDecoration(labelText: 'Localité'),
                  onChanged: controller.setLocality,
                ),
                const SizedBox(height: 20),
                Text(
                  "Tranche d'âge",
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                ChipSelector(
                  options: _ageRanges,
                  selected: form.ageRange,
                  onSelected: controller.setAgeRange,
                ),
                const SizedBox(height: 20),
                Text(
                  "Niveau d'éducation",
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                ChipSelector(
                  options: _educationLevels,
                  selected: form.education,
                  onSelected: controller.setEducation,
                ),
                if (form.education == 'Autre') ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: _educationOtherController,
                    decoration: const InputDecoration(labelText: 'Précisez le niveau'),
                    onChanged: controller.setEducationOther,
                  ),
                ],
                const SizedBox(height: 20),
                Text(
                  'Profession',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                ChipSelector(
                  options: _professions,
                  selected: form.profession,
                  onSelected: controller.setProfession,
                ),
                if (form.profession == 'Autre') ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: _professionOtherController,
                    decoration: const InputDecoration(labelText: 'Précisez la profession'),
                    onChanged: controller.setProfessionOther,
                  ),
                ],
                const SizedBox(height: 20),
                Text(
                  'Pratique spirituelle (facultatif)',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                ChipSelector(
                  options: _spiritualPractices,
                  selected: form.spiritualPractice,
                  onSelected: controller.setSpiritualPractice,
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: form.isComplete ? _submit : null,
                  child: const Text('Continuer'),
                ),
              ],
            ),
          ),
        ),
      ),
      backgroundColor: AppColors.background,
    );
  }
}
