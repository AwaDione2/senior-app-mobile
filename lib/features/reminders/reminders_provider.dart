import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../auth/auth_provider.dart';

enum ReminderType { rendezVous, medicament, hydratation, etirement, autre }

extension ReminderTypeX on ReminderType {
  String get apiValue => switch (this) {
        ReminderType.rendezVous => 'RendezVous',
        ReminderType.medicament => 'Medicament',
        ReminderType.hydratation => 'Hydratation',
        ReminderType.etirement => 'Etirement',
        ReminderType.autre => 'Autre',
      };

  String get label => switch (this) {
        ReminderType.rendezVous => 'Rendez-vous',
        ReminderType.medicament => 'Médicament',
        ReminderType.hydratation => 'Boire de l\'eau',
        ReminderType.etirement => 'Étirements',
        ReminderType.autre => 'Autre',
      };

  /// Hydratation/Étirement default to "chaque jour" in the add sheet —
  /// a one-off water reminder isn't really what anyone wants.
  bool get suggestsDaily => this == ReminderType.hydratation || this == ReminderType.etirement;

  static ReminderType fromApi(String v) => switch (v) {
        'RendezVous' => ReminderType.rendezVous,
        'Medicament' => ReminderType.medicament,
        'Hydratation' => ReminderType.hydratation,
        'Etirement' => ReminderType.etirement,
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
