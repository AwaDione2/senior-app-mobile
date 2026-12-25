import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../auth/auth_provider.dart';

enum ReminderType { rendezVous, medicament, hydratation, etirement, priere, repas, autre }

extension ReminderTypeX on ReminderType {
  String get apiValue => switch (this) {
        ReminderType.rendezVous => 'RendezVous',
        ReminderType.medicament => 'Medicament',
        ReminderType.hydratation => 'Hydratation',
        ReminderType.etirement => 'Etirement',
        ReminderType.priere => 'Priere',
        ReminderType.repas => 'Repas',
        ReminderType.autre => 'Autre',
      };

  String get label => switch (this) {
        ReminderType.rendezVous => 'Rendez-vous',
        ReminderType.medicament => 'Médicament',
        ReminderType.hydratation => 'Boire de l\'eau',
        ReminderType.etirement => 'Étirements',
        ReminderType.priere => 'Prière',
        ReminderType.repas => 'Repas équilibré',
        ReminderType.autre => 'Autre',
      };

  /// Hydratation/Étirement/Prière/Repas default to "chaque jour" in the
  /// add sheet — a one-off water or prayer reminder isn't really what
  /// anyone wants. Also doubles as "this is a lifestyle preset" (has a
  /// [defaultLabel] and a [whyItMatters] blurb), vs. RendezVous/Medicament/
  /// Autre, which stay free-text and user-authored.
  bool get suggestsDaily =>
      this == ReminderType.hydratation ||
      this == ReminderType.etirement ||
      this == ReminderType.priere ||
      this == ReminderType.repas;

  /// Pre-fills the label when a lifestyle preset chip is tapped — empty
  /// for the free-text types, which stay whatever the user types.
  String get defaultLabel => switch (this) {
        ReminderType.hydratation => 'Boire de l\'eau',
        ReminderType.etirement => 'Faire quelques étirements',
        ReminderType.priere => 'Prière / lecture spirituelle',
        ReminderType.repas => 'Repas équilibré, moins de sucre et de sel',
        _ => '',
      };

  /// One line on *why* this habit matters — shown under the type picker
  /// when a lifestyle preset is selected, per direct feedback: rappeler
  /// l'acte seul, pas de contenu approfondi, mais en dire l'utilité.
  String? get whyItMatters => switch (this) {
        ReminderType.hydratation =>
          "Boire régulièrement aide à prévenir la fatigue et les baisses de tension, plus fréquentes avec l'âge.",
        ReminderType.etirement =>
          "Quelques étirements chaque jour entretiennent la souplesse et réduisent les douleurs articulaires.",
        ReminderType.priere => 'Un moment de recueillement chaque jour, pour la sérénité de l\'esprit.',
        ReminderType.repas =>
          'Moins de sucre et de sel aide à préserver le cœur et la tension artérielle.',
        _ => null,
      };

  static ReminderType fromApi(String v) => switch (v) {
        'RendezVous' => ReminderType.rendezVous,
        'Medicament' => ReminderType.medicament,
        'Hydratation' => ReminderType.hydratation,
        'Etirement' => ReminderType.etirement,
        'Priere' => ReminderType.priere,
        'Repas' => ReminderType.repas,
        _ => ReminderType.autre,
      };
}

class Reminder {
  Reminder({
    required this.id,
    required this.type,
    required this.label,
    required this.scheduledAt,
    required this.repeatDaily,
  });

  final String id;
  final ReminderType type;
  final String label;
  final DateTime scheduledAt;
  final bool repeatDaily;

  factory Reminder.fromJson(Map<String, dynamic> json) => Reminder(
        id: json['id'] as String,
        type: ReminderTypeX.fromApi(json['type'] as String),
        label: json['label'] as String,
        scheduledAt: DateTime.parse(json['scheduledAt'] as String).toLocal(),
        repeatDaily: json['repeatDaily'] as bool? ?? false,
      );
}

/// GET /reminders — this user's rendez-vous/médicament reminders, soonest first.
final remindersProvider = FutureProvider<List<Reminder>>((ref) async {
  final token = ref.watch(authTokenProvider);
  final res = await ApiClient(token: token).getList('/reminders');
  return res.map((e) => Reminder.fromJson(e as Map<String, dynamic>)).toList();
});

Future<Reminder> createReminder(
  String? token, {
  required ReminderType type,
  required String label,
  required DateTime scheduledAt,
  bool repeatDaily = false,
}) async {
  final res = await ApiClient(token: token).post('/reminders', {
    'type': type.apiValue,
    'label': label,
    'scheduledAt': scheduledAt.toUtc().toIso8601String(),
    'repeatDaily': repeatDaily,
  });
  return Reminder.fromJson(res);
}

Future<void> deleteReminder(String? token, String id) =>
    ApiClient(token: token).delete('/reminders/$id');
