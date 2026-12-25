import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/chip_icons.dart';
import '../../core/theme.dart';
import '../../core/widgets/app_bottom_nav.dart';
import '../auth/auth_provider.dart';
import '../onboarding/interests_provider.dart';
import '../onboarding/profile_provider.dart';
import 'profile_view_provider.dart';

/// Reached from the icon on Accueil's header, not a bottom-nav tab —
/// that tab became "Aide" (external UX review, 2026-12). Not one of the
/// 7 mockup screens either way; built on request once onboarding data
/// existed to show.
class ProfileViewScreen extends ConsumerWidget {
  const ProfileViewScreen({super.key});

  void _logout(BuildContext context, WidgetRef ref) {
    // Clear everything tied to this session so a different account
    // logging in next doesn't see stale data from this one.
    ref.read(authTokenProvider.notifier).set(null);
    ref.invalidate(profileViewProvider);
    ref.invalidate(profileFormProvider);
    ref.invalidate(interestsSelectionProvider);
    ref.invalidate(signupCredentialsProvider);
    context.go('/login');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileViewProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: profile.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('Profil indisponible : $e')),
                data: (p) => _ProfileBody(profile: p, onLogout: () => _logout(context, ref)),
              ),
            ),
            const AppBottomNav(),
          ],
        ),
      ),
    );
  }
}

class _ProfileBody extends StatelessWidget {
  const _ProfileBody({required this.profile, required this.onLogout});
  final ProfileView profile;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: AppColors.primary,
              child: Text(
                profile.initials,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(profile.fullName ?? '—',
                      style: Theme.of(context).textTheme.titleMedium),
                  if (profile.username != null)
                    Text('@${profile.username}', style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        _InfoCard(profile: profile),
        if (profile.interests.isNotEmpty) ...[
          const SizedBox(height: 22),
          Text("CENTRES D'INTÉRÊT",
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.4,
                  )),
          const SizedBox(height: 10),
          _ReadOnlyChips(options: profile.interests),
        ],
        if (profile.topics.isNotEmpty) ...[
          const SizedBox(height: 18),
          Text('SUJETS À DÉBATTRE',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.4,
                  )),
          const SizedBox(height: 10),
          _ReadOnlyChips(options: profile.topics),
        ],
        const SizedBox(height: 28),
        OutlinedButton.icon(
          onPressed: () => context.push('/reminders'),
          icon: const Icon(Icons.notifications_outlined, size: 18),
          label: const Text('Mes rappels santé'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primary,
            side: const BorderSide(color: AppColors.primary),
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: onLogout,
          icon: const Icon(Icons.logout, size: 18),
          label: const Text('Se déconnecter'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.errorText,
            side: const BorderSide(color: AppColors.errorText),
          ),
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.profile});
  final ProfileView profile;

  @override
  Widget build(BuildContext context) {
    final rows = [
      (Icons.work_outline, profile.profession),
      (Icons.location_on_outlined, profile.locality),
      (Icons.map_outlined, profile.region),
      (Icons.public, profile.country),
      // "Pas de préférence" n'apporte rien à afficher ici — seule une
      // vraie réponse (Islam/Christianisme) vaut la peine d'être montrée.
      (
        Icons.self_improvement_outlined,
        profile.spiritualPractice == 'Pas de préférence' ? null : profile.spiritualPractice,
      ),
    ].where((r) => r.$2 != null && r.$2!.isNotEmpty).toList();

    if (rows.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Divider(height: 1, color: AppColors.border),
            ),
            Row(
              children: [
                Icon(rows[i].$1, size: 18, color: AppColors.mutedText),
                const SizedBox(width: 10),
                Text(rows[i].$2!, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ReadOnlyChips extends StatelessWidget {
  const _ReadOnlyChips({required this.options});
  final List<String> options;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((o) {
        final icon = chipIconFor(o);
        return Chip(
          avatar: icon != null ? Icon(icon, size: 17, color: AppColors.primary) : null,
          label: Text(o),
          backgroundColor: AppColors.surface,
          labelStyle: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w500),
          side: const BorderSide(color: AppColors.border),
          shape: const StadiumBorder(),
        );
      }).toList(),
    );
  }
}
