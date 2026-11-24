import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../core/widgets/app_bottom_nav.dart';
import 'activities_provider.dart';

/// Maquette : Ecran4-RDV.dc.html ("4 · Activités de groupe").
class ActivitiesScreen extends ConsumerWidget {
  const ActivitiesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activities = ref.watch(activitiesProvider);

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
                  Text('Activités de groupe', style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 6),
                  Text('Des séances animées à heure fixe, ouvertes à tous',
                      style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
            Expanded(
              child: activities.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('Activités indisponibles : $e')),
                data: (items) => _GroupedList(items: items),
              ),
            ),
            const AppBottomNav(current: AppTab.activities),
          ],
        ),
      ),
    );
  }
}

class _GroupedList extends StatelessWidget {
  const _GroupedList({required this.items});
  final List<GroupActivity> items;

  @override
  Widget build(BuildContext context) {
    // Groups consecutive activities by the day label before " · " in
    // `when` (e.g. "Aujourd'hui" in "Aujourd'hui · 15h00") — mirrors the
    // "AUJOURD'HUI" / "DEMAIN" section headers in the mockup.
    final sections = <String, List<GroupActivity>>{};
    for (final item in items) {
      final day = item.when.split('·').first.trim();
      sections.putIfAbsent(day, () => []).add(item);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      children: [
        for (final entry in sections.entries) ...[
          Text(entry.key.toUpperCase(),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                  )),
          const SizedBox(height: 10),
          for (final activity in entry.value) _ActivityCard(activity: activity),
          const SizedBox(height: 14),
        ],
      ],
    );
  }
}

class _ActivityCard extends ConsumerStatefulWidget {
  const _ActivityCard({required this.activity});
  final GroupActivity activity;

  @override
  ConsumerState<_ActivityCard> createState() => _ActivityCardState();
}

class _ActivityCardState extends ConsumerState<_ActivityCard> {
  bool _joining = false;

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

  void _openThread() {
    context.push('/activities/${widget.activity.id}/thread', extra: widget.activity);
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.activity;
    final joined = ref.watch(joinedActivitiesProvider).contains(a.id);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(a.title,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w700, fontSize: 16.5)),
          const SizedBox(height: 4),
          Text(
            a.coach != null ? '${a.when} · ${a.coach}' : a.when,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.tagBg,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(a.tag,
                style: const TextStyle(
                    fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.primary)),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: joined
                ? OutlinedButton(onPressed: _openThread, child: const Text('Voir la discussion'))
                : ElevatedButton(
                    onPressed: _joining ? null : _join,
                    style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(44)),
                    child: _joining
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Text('Rejoindre'),
                  ),
          ),
        ],
      ),
    );
  }
}
