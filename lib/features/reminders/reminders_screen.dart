import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/local_notifications.dart';
import '../../core/theme.dart';
import '../auth/auth_provider.dart';
import 'reminders_provider.dart';

/// "Système de rappel de rendez-vous ou prise de médicament" — reached
/// from Profil. Reminders are stored on the API (so they survive a
/// reinstall) but the actual notification fires on-device, scheduled
/// right when the reminder is created — see LocalNotifications.
class RemindersScreen extends ConsumerStatefulWidget {
  const RemindersScreen({super.key});

  @override
  ConsumerState<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends ConsumerState<RemindersScreen> {
  @override
  void initState() {
    super.initState();
    LocalNotifications.requestPermission();
  }

  Future<void> _delete(Reminder r) async {
    final token = ref.read(authTokenProvider);
    await LocalNotifications.cancel(r.id);
    await deleteReminder(token, r.id);
    ref.invalidate(remindersProvider);
  }

  Future<void> _openAddSheet() async {
    final created = await showModalBottomSheet<Reminder>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const _AddReminderSheet(),
    );
    if (created != null) {
      await LocalNotifications.schedule(
        reminderId: created.id,
        title: created.type.label,
        body: created.label,
        scheduledAt: created.scheduledAt,
        repeatDaily: created.repeatDaily,
      );
      ref.invalidate(remindersProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reminders = ref.watch(remindersProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () => context.pop(),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text('Mes rappels', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text('Rendez-vous, médicaments, et vos habitudes du jour (eau, étirements).',
                  style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 20),
              Expanded(
                child: reminders.when(
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Center(child: Text('Rappels indisponibles : $e')),
                  data: (list) => list.isEmpty
                      ? Center(
                          child: Text("Aucun rappel pour l'instant.",
                              style: Theme.of(context).textTheme.bodySmall),
                        )
                      : ListView.separated(
                          itemCount: list.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 10),
                          itemBuilder: (_, i) => _ReminderTile(
                            reminder: list[i],
                            onDelete: () => _delete(list[i]),
                          ),
                        ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: FilledButton.icon(
                  onPressed: _openAddSheet,
                  icon: const Icon(Icons.add),
                  label: const Text('Ajouter un rappel'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    minimumSize: const Size(double.infinity, 52),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReminderTile extends StatelessWidget {
  const _ReminderTile({required this.reminder, required this.onDelete});
  final Reminder reminder;
  final VoidCallback onDelete;

  IconData get _icon => switch (reminder.type) {
        ReminderType.rendezVous => Icons.event_outlined,
        ReminderType.medicament => Icons.medication_outlined,
        ReminderType.hydratation => Icons.water_drop_outlined,
        ReminderType.etirement => Icons.self_improvement,
        ReminderType.priere => Icons.volunteer_activism_outlined,
        ReminderType.repas => Icons.restaurant_outlined,
        ReminderType.autre => Icons.notifications_outlined,
      };

  @override
  Widget build(BuildContext context) {
    // Un rappel quotidien n'a pas de "date" qui compte — seule l'heure
    // se répète (voir LocalNotifications.schedule) — donc on ne montre
    // que ça, pas un jour qui ne reviendra jamais tel quel.
    final fmt = reminder.repeatDaily ? DateFormat("HH'h'mm", 'fr_FR') : DateFormat("EEEE d MMMM 'à' HH'h'mm", 'fr_FR');
    final when = reminder.repeatDaily ? 'Tous les jours à ${fmt.format(reminder.scheduledAt)}' : fmt.format(reminder.scheduledAt);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(color: AppColors.tagBg, shape: BoxShape.circle),
            child: Icon(_icon, color: AppColors.primary, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(reminder.label,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(when, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: AppColors.errorText),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}

class _AddReminderSheet extends ConsumerStatefulWidget {
  const _AddReminderSheet();

  @override
  ConsumerState<_AddReminderSheet> createState() => _AddReminderSheetState();
}

class _AddReminderSheetState extends ConsumerState<_AddReminderSheet> {
  ReminderType _type = ReminderType.medicament;
  final _labelController = TextEditingController();
  DateTime _date = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _time = const TimeOfDay(hour: 8, minute: 0);
  bool _repeatDaily = false;
  bool _saving = false;
  String? _error;
  // Le dernier libellé qu'on a nous-même posé dans le champ, pour ne
  // jamais écraser un texte que la personne a tapé à la main.
  String _lastAutoLabel = '';

  void _setType(ReminderType t) {
    setState(() {
      _type = t;
      // Eau/étirements/prière/repas n'ont de sens qu'en rappel
      // quotidien — on présélectionne, sans empêcher de décocher.
      _repeatDaily = t.suggestsDaily;
      if (t.defaultLabel.isNotEmpty &&
          (_labelController.text.isEmpty || _labelController.text == _lastAutoLabel)) {
        _labelController.text = t.defaultLabel;
        _lastAutoLabel = t.defaultLabel;
      }
    });
    if (t.suggestsDaily) _pickTime();
  }

  @override
  void dispose() {
    _labelController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) setState(() => _time = picked);
  }

  Future<void> _save() async {
    if (_labelController.text.trim().isEmpty) {
      setState(() => _error = 'Décrivez le rappel (ex. "Prendre le traitement")');
      return;
    }
    DateTime scheduledAt;
    if (_repeatDaily) {
      // Seule l'heure compte pour un rappel quotidien — on part
      // d'aujourd'hui, et si cette heure est déjà passée, l'appareil
      // commencera demain (voir LocalNotifications.schedule).
      final now = DateTime.now();
      scheduledAt = DateTime(now.year, now.month, now.day, _time.hour, _time.minute);
    } else {
      scheduledAt = DateTime(_date.year, _date.month, _date.day, _time.hour, _time.minute);
      if (scheduledAt.isBefore(DateTime.now())) {
        setState(() => _error = "Choisissez une date dans le futur");
        return;
      }
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final token = ref.read(authTokenProvider);
      final reminder = await createReminder(
        token,
        type: _type,
        label: _labelController.text.trim(),
        scheduledAt: scheduledAt,
        repeatDaily: _repeatDaily,
      );
      if (mounted) Navigator.of(context).pop(reminder);
    } catch (e) {
      setState(() {
        _saving = false;
        _error = 'Impossible de créer le rappel — vérifiez votre connexion';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 20, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Nouveau rappel', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            children: ReminderType.values.map((t) {
              final selected = t == _type;
              return ChoiceChip(
                label: Text(t.label),
                selected: selected,
                onSelected: (_) => _setType(t),
                selectedColor: AppColors.tagBg,
                labelStyle: TextStyle(
                  color: selected ? AppColors.primary : AppColors.ink,
                  fontWeight: FontWeight.w600,
                ),
              );
            }).toList(),
          ),
          if (_type.whyItMatters != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.tagBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline, size: 18, color: AppColors.brandTeal),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(_type.whyItMatters!,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: AppColors.ink)),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          TextField(
            controller: _labelController,
            decoration: const InputDecoration(
              labelText: 'Description',
              hintText: 'Ex. Prendre le traitement du matin',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _repeatDaily,
            onChanged: (v) => setState(() => _repeatDaily = v),
            title: const Text('Se répète tous les jours à cette heure'),
            activeTrackColor: AppColors.primary,
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              if (!_repeatDaily) ...[
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_today_outlined, size: 18),
                    label: Text(DateFormat('d MMM yyyy', 'fr_FR').format(_date)),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pickTime,
                  icon: const Icon(Icons.access_time, size: 18),
                  label: Text(_time.format(context)),
                ),
              ),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: AppColors.errorText)),
          ],
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _saving ? null : _save,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              minimumSize: const Size(double.infinity, 52),
            ),
            child: _saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }
}
