import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../auth/auth_provider.dart';

enum ReminderType { rendezVous, medicament, autre }

extension ReminderTypeX on ReminderType {
  String get apiValue => switch (this) {
        ReminderType.rendezVous => 'RendezVous',
        ReminderType.medicament => 'Medicament',
        ReminderType.autre => 'Autre',
      };

  String get label => switch (this) {
        ReminderType.rendezVous => 'Rendez-vous',
        ReminderType.medicament => 'Médicament',
        ReminderType.autre => 'Autre',
      };

  static ReminderType fromApi(String v) => switch (v) {
        'RendezVous' => ReminderType.rendezVous,
        'Medicament' => ReminderType.medicament,
        _ => ReminderType.autre,
      };
}

class Reminder {
  Reminder({
    required this.id,
    required this.type,
    required this.label,
    required this.scheduledAt,
  });

  final String id;
  final ReminderType type;
  final String label;
  final DateTime scheduledAt;

  factory Reminder.fromJson(Map<String, dynamic> json) => Reminder(
        id: json['id'] as String,
        type: ReminderTypeX.fromApi(json['type'] as String),
        label: json['label'] as String,
        scheduledAt: DateTime.parse(json['scheduledAt'] as String).toLocal(),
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
}) async {
  final res = await ApiClient(token: token).post('/reminders', {
    'type': type.apiValue,
    'label': label,
    'scheduledAt': scheduledAt.toUtc().toIso8601String(),
  });
  return Reminder.fromJson(res);
}

Future<void> deleteReminder(String? token, String id) =>
    ApiClient(token: token).delete('/reminders/$id');
