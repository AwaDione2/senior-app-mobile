import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../core/widgets/app_bottom_nav.dart';

/// Reached from the bottom nav's "Aide" tab — replaces "Profil" there
/// (external UX review, 2026-12: always-available help beats a tab the
/// senior rarely needs). Static FAQ for now; the coach contact card is
/// the one dynamic piece worth adding once coach assignment exists
/// server-side.
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  static const _faqs = [
    (
      'Comment rejoindre une activité ?',
      "Ouvrez l'onglet Activités, choisissez une séance et appuyez sur "
          '« Rejoindre la session ». Votre coach vous y retrouve à l\'heure indiquée.',
    ),
    (
      'Comment écouter un contenu audio ?',
      'Sur Accueil, appuyez sur le bouton ▶ à côté du titre. La lecture '
          'continue même si vous changez d\'écran.',
    ),
    (
      'Je ne me souviens plus de mon mot de passe',
      'Contactez votre coach : il peut réinitialiser votre accès sans que '
          'vous ayez à retenir un nouveau mot de passe.',
    ),
    (
      'Mes données de santé sont-elles privées ?',
      "Oui. Vos rappels santé ne sont visibles que par vous et votre "
          'médecin référent, jamais publiés sur le forum.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Aide', style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 6),
                  Text('Les réponses aux questions les plus fréquentes',
                      style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                children: [
                  for (final faq in _faqs) _FaqCard(question: faq.$1, answer: faq.$2),
                  const SizedBox(height: 8),
                  _ContactCard(),
                ],
              ),
            ),
            const AppBottomNav(current: AppTab.help),
          ],
        ),
      ),
    );
  }
}

class _FaqCard extends StatelessWidget {
  const _FaqCard({required this.question, required this.answer});
  final String question;
  final String answer;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(question,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w700, fontSize: 17)),
          const SizedBox(height: 6),
          Text(answer, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.tagBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.support_agent, color: AppColors.primary, size: 28),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Besoin d\'aide maintenant ?',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text('Parlez-en directement à votre coach, dans votre groupe.',
                    style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
