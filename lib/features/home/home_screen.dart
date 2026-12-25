import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api_client.dart';
import '../../core/category_images.dart';
import '../../core/local_notifications.dart';
import '../../core/theme.dart';
import '../../core/widgets/app_bottom_nav.dart';
import '../activities/activities_provider.dart';
import 'home_provider.dart';

/// Maquette : Ecran3-Accueil.dc.html ("3 · Accueil personnalisé"), restylée
/// sur la Direction C (style WhatsApp) validée sur le canvas de design.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Même point d'entrée que les rappels RDV/médicament (Reminders) :
    // demander la permission ici, au premier écran que tout le monde
    // ouvre, pas seulement sur un écran annexe.
    LocalNotifications.requestPermission();
    LocalNotifications.scheduleDailyDigest();
  }

  @override
  Widget build(BuildContext context) {
    final content = ref.watch(homeContentProvider);
    final nextActivity = ref.watch(nextActivityProvider);
    final dailyDigest = ref.watch(dailyDigestProvider);
    final userName = ref.watch(currentUserNameProvider).value;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                // 24px both sides — a right margin that was missing left
                // trailing text ("4 semaines", "12 min") looking clipped
                // against the screen edge (external UX review, 2026-12).
                padding: const EdgeInsets.fromLTRB(24, 18, 24, 16),
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Bonjour', style: Theme.of(context).textTheme.bodySmall),
                            const SizedBox(height: 2),
                            Text(userName ?? 'Bon retour parmi nous',
                                style: Theme.of(context).textTheme.headlineSmall),
                            const SizedBox(height: 4),
                            // Petite touche de personnalisation demandée :
                            // rend l'accueil plus chaleureux sans ajouter
                            // d'information nouvelle (revue UX, 2026-12).
                            Text('Voici ce qui vous attend aujourd\'hui.',
                                style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      ),
                      // Profil n'est plus un onglet du bas (remplacé par
                      // Aide) — on y accède d'ici (revue UX externe, 2026-12).
                      IconButton(
                        onPressed: () => context.push('/profile'),
                        icon: const Icon(Icons.account_circle_outlined, size: 30),
                        color: AppColors.mutedText,
                        tooltip: 'Mon profil',
                      ),
                    ],
                  ),
                  // Le rituel quotidien : premier bloc actionnable de
                  // l'écran, avant même la prochaine activité — c'est elle
                  // qui donne une raison de revenir chaque jour (2026-12).
                  Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: dailyDigest.when(
                      loading: () => const SizedBox.shrink(),
                      error: (_, _) => const SizedBox.shrink(),
                      data: (digest) =>
                          digest == null ? const SizedBox.shrink() : _DailyDigestCard(item: digest),
                    ),
                  ),
                  // Ordre conseillé : bonjour → prochaine activité → quelques
                  // contenus → (Aide, toujours accessible depuis la barre).
                  Padding(
                    padding: const EdgeInsets.only(top: 10, bottom: 10),
                    child: Text('Votre prochaine activité',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontWeight: FontWeight.w600)),
                  ),
                  nextActivity.when(
                    loading: () => const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    // 404 = vraiment aucune activité à venir, pas une panne
                    // — un message chaleureux, pas un message d'erreur brut
                    // (revue UX, 2026-12 : "prévoir des états vides").
                    error: (e, _) => e is ApiException && e.statusCode == 404
                        ? const _EmptyStateCard(
                            icon: Icons.event_available_outlined,
                            message: 'Aucune activité prévue pour le moment.',
                          )
                        : Text('Activités indisponibles : $e'),
                    data: (activity) => _NextActivityCard(activity: activity),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 22, bottom: 2),
                    child: Text('Quelques contenus à découvrir',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontWeight: FontWeight.w600)),
                  ),
                  content.when(
                    loading: () => const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    error: (e, _) => Text('Contenu indisponible : $e'),
                    data: (items) => items.isEmpty
                        ? const _EmptyStateCard(
                            icon: Icons.menu_book_outlined,
                            message: 'Aucun contenu disponible pour le moment.',
                          )
                        : Column(
                            children: items
                                .take(3)
                                .map((item) => _ContentCard(item: item))
                                .toList(),
                          ),
                  ),
                ],
              ),
            ),
            const AppBottomNav(current: AppTab.home),
          ],
        ),
      ),
    );
  }
}

/// "Ma radio du jour" — a single tap, prominently above everything else
/// on Accueil, into whatever the content team recorded this morning
/// (résumé d'actualité, message du gériatre ou de la coach, à tour de
/// rôle). The one daily habit this app is actually betting on — see the
/// "rituel quotidien" discussion, 2026-12.
class _DailyDigestCard extends StatelessWidget {
  const _DailyDigestCard({required this.item});
  final ContentItem item;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => context.push('/content/${item.id}'),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(18)),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              child: const Icon(Icons.play_arrow, color: AppColors.primary, size: 26),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Ma radio du jour',
                      style:
                          TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18)),
                  const SizedBox(height: 2),
                  Text(item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 14)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(item.length, style: const TextStyle(color: Colors.white, fontSize: 14)),
          ],
        ),
      ),
    );
  }
}

/// Shared empty state for "pas d'activité"/"pas de contenu" — a calm
/// message instead of a blank space or a raw error (revue UX, 2026-12 :
/// "prévoir des états vides : aucune activité prévue, aucun contenu
/// disponible, etc.").
class _EmptyStateCard extends StatelessWidget {
  const _EmptyStateCard({required this.icon, required this.message});
  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.mutedText, size: 28),
          const SizedBox(height: 8),
          Text(message,
              textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _FormatStyle {
  const _FormatStyle(this.bg, this.iconColor, this.icon);
  final Color bg;
  final Color iconColor;
  final IconData icon;
}

_FormatStyle _styleFor(String format) {
  switch (format) {
    case 'Audio':
      return const _FormatStyle(AppColors.circleAudioBg, AppColors.circleAudioIcon, Icons.graphic_eq);
    case 'Programme':
      return const _FormatStyle(
          AppColors.circleProgrammeBg, AppColors.circleProgrammeIcon, Icons.checklist);
    default:
      return const _FormatStyle(
          AppColors.circleArticleBg, AppColors.circleArticleIcon, Icons.description_outlined);
  }
}

/// Une vraie carte plutôt qu'une ligne de liste discrète : grande image,
/// et un chevron qui montre que c'est ouvrable — la liste fine ne disait
/// pas qu'on pouvait taper dessus (revue UX, 2026-12 : "cartes plus
/// visuelles... une indication permettant de comprendre qu'on peut
/// ouvrir le contenu").
class _ContentCard extends StatelessWidget {
  const _ContentCard({required this.item});
  final ContentItem item;

  @override
  Widget build(BuildContext context) {
    final style = _styleFor(item.format);
    final imageUrl = item.tags.isEmpty ? null : categoryImageUrl(item.tags.first);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push('/content/${item.id}'),
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.surfaceMuted,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Les photos de catégorie sont carrées (1:1) — une hauteur
              // fixe de 120px sur une carte pleine largeur ne gardait
              // qu'une mince bande centrale du carré, coupant le sujet
              // (visage, livre, journal). Un AspectRatio assorti au format
              // source montre la photo en entier (retour direct, 2026-12 :
              // "les images sont mal affichées").
              AspectRatio(
                aspectRatio: 1,
                child: imageUrl == null
                    ? ColoredBox(
                        color: style.bg,
                        child: Center(child: Icon(style.icon, color: style.iconColor, size: 36)),
                      )
                    : Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => ColoredBox(
                          color: style.bg,
                          child: Center(child: Icon(style.icon, color: style.iconColor, size: 36)),
                        ),
                      ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.title,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(fontWeight: FontWeight.w700, fontSize: 16)),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Text(item.format,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(fontSize: 15, color: AppColors.primary)),
                              const Text(' · ', style: TextStyle(color: AppColors.mutedText)),
                              Text(item.length,
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 15)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: AppColors.mutedText),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Label text for the activity's pill, from its real `startAt` when the
/// API provides one, falling back to a static "À venir" otherwise (the
/// honest default before every activity had a structured start time —
/// external UX review, 2026-12, caught the old always-"À venir" badge
/// showing a session already an hour in the past).
String _statusLabel(GroupActivity activity) {
  final start = activity.startAt;
  switch (activity.status) {
    case null:
      return 'À venir';
    case ActivityStatus.upcoming:
      final minutes = start!.difference(DateTime.now()).inMinutes;
      return minutes <= 60 ? 'Dans $minutes min' : 'À venir';
    case ActivityStatus.ongoing:
      return 'En cours';
    case ActivityStatus.past:
      return 'Terminée';
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.activity});
  final GroupActivity activity;

  @override
  Widget build(BuildContext context) {
    final isOngoing = activity.status == ActivityStatus.ongoing;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: isOngoing ? AppColors.primary : AppColors.tagBg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(_statusLabel(activity),
          style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: isOngoing ? Colors.white : AppColors.brandTeal)),
    );
  }
}

class _NextActivityCard extends ConsumerStatefulWidget {
  const _NextActivityCard({required this.activity});
  final GroupActivity activity;

  @override
  ConsumerState<_NextActivityCard> createState() => _NextActivityCardState();
}

class _NextActivityCardState extends ConsumerState<_NextActivityCard> {
  bool _joining = false;

  void _openThread() {
    context.push('/activities/${widget.activity.id}/thread', extra: widget.activity);
  }

  Future<void> _join() async {
    setState(() => _joining = true);
    try {
      await joinActivity(widget.activity.id);
      if (mounted) {
        ref.read(joinedActivitiesProvider.notifier).add(widget.activity.id);
        _openThread();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(AppTheme.errorSnackBar('Échec de l\'inscription : $e'));
      }
    } finally {
      if (mounted) setState(() => _joining = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final activity = widget.activity;
    final joined = ref.watch(joinedActivitiesProvider).contains(activity.id);
    return Container(
      // Carte légèrement moins haute qu'avant (16→14 de marge, 12→10
      // avant le bouton) — elle prenait trop de place à l'écran (revue
      // UX, 2026-12).
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Neutre plutôt que violet : ce cercle est décoratif, pas un
              // indicateur de format — le violet à côté du bouton vert
              // lisait comme une deuxième couleur d'action (revue UX
              // externe, 2026-12 : "une seule couleur d'action").
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: AppColors.borderStrong,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.groups_outlined, color: AppColors.mutedText, size: 19),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(activity.title,
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(fontWeight: FontWeight.w700, fontSize: 16.5)),
                    const SizedBox(height: 3),
                    // Heure (et lieu, si un jour l'API en propose un) mis
                    // en avant par une icône + un texte plus marqué que le
                    // simple gris discret d'avant (revue UX, 2026-12).
                    Row(
                      children: [
                        const Icon(Icons.schedule, size: 15, color: AppColors.mutedText),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            activity.coach != null
                                ? '${activity.when} · ${activity.coach}'
                                : activity.when,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(fontWeight: FontWeight.w600, color: AppColors.ink),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              _StatusPill(activity: activity),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: joined
                ? OutlinedButton(
                    onPressed: _openThread,
                    style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(46)),
                    child: const Text('Voir la discussion'),
                  )
                : ElevatedButton(
                    onPressed: _joining ? null : _join,
                    style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(46)),
                    child: _joining
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : Text(activity.status == ActivityStatus.past
                            ? 'Revoir la session'
                            : 'Rejoindre la session'),
                  ),
          ),
        ],
      ),
    );
  }
}
