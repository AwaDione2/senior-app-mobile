import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/category_images.dart';
import '../../core/theme.dart';
import '../../core/widgets/app_bottom_nav.dart';
import '../activities/activities_provider.dart';
import 'home_provider.dart';

/// Maquette : Ecran3-Accueil.dc.html ("3 · Accueil personnalisé"), restylée
/// sur la Direction C (style WhatsApp) validée sur le canvas de design.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ref.watch(homeContentProvider);
    final nextActivity = ref.watch(nextActivityProvider);
    final userName = ref.watch(currentUserNameProvider).value;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Bonjour', style: Theme.of(context).textTheme.bodySmall),
                      const SizedBox(height: 2),
                      Text(userName ?? 'Bon retour parmi nous',
                          style: Theme.of(context).textTheme.headlineSmall),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 18, bottom: 2),
                    child: Text('Recommandé pour vous',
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
                    data: (items) => Column(
                      children: items
                          .take(4)
                          .map((item) => _ContentRow(item: item))
                          .toList(),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 22, bottom: 10),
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
                    error: (e, _) => Text('Activités indisponibles : $e'),
                    data: (activity) => _NextActivityCard(activity: activity),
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

class _ContentRow extends StatelessWidget {
  const _ContentRow({required this.item});
  final ContentItem item;

  @override
  Widget build(BuildContext context) {
    final style = _styleFor(item.format);
    final imageUrl = item.tags.isEmpty ? null : categoryImageUrl(item.tags.first);
    return InkWell(
      onTap: () => context.push('/content/${item.id}'),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: imageUrl == null
                  ? Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(color: style.bg, shape: BoxShape.circle),
                      child: Icon(style.icon, color: style.iconColor, size: 24),
                    )
                  : Image.network(
                      imageUrl,
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(color: style.bg, shape: BoxShape.circle),
                        child: Icon(style.icon, color: style.iconColor, size: 24),
                      ),
                    ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.title,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w700, fontSize: 16)),
                  const SizedBox(height: 2),
                  Text(item.format, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            Text(item.length,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: AppColors.mutedText, fontSize: 12.5)),
          ],
        ),
      ),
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
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: AppColors.circleProgrammeBg,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.groups_outlined, color: AppColors.circleProgrammeIcon, size: 19),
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
                    const SizedBox(height: 2),
                    Text(
                      activity.coach != null ? '${activity.when} · ${activity.coach}' : activity.when,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: joined
                ? OutlinedButton(onPressed: _openThread, child: const Text('Voir la discussion'))
                : ElevatedButton(
                    onPressed: _joining ? null : _join,
                    child: _joining
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Text('Rejoindre la session'),
                  ),
          ),
        ],
      ),
    );
  }
}
