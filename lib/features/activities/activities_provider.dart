import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';

enum ActivityStatus { upcoming, ongoing, past }

class GroupActivity {
  GroupActivity({
    required this.id,
    required this.title,
    required this.when,
    this.startAt,
    required this.tag,
    this.coach,
  });

  final String id;
  final String title;
  final String when;
  final DateTime? startAt;
  final String tag;
  final String? coach;

  /// The API doesn't track a session length, only its start — 60 min
  /// covers this app's activities (coaching calls, forums) comfortably
  /// enough to tell "en cours" from "terminée" without over-claiming
  /// precision the data doesn't have.
  static const _assumedDuration = Duration(minutes: 60);

  /// Null when `startAt` is unset (legacy row with only a free-text
  /// `when`) — callers should fall back to the plain label, not guess.
  ActivityStatus? get status {
    final start = startAt;
    if (start == null) return null;
    final now = DateTime.now();
    if (now.isBefore(start)) return ActivityStatus.upcoming;
    if (now.isBefore(start.add(_assumedDuration))) return ActivityStatus.ongoing;
    return ActivityStatus.past;
  }

  factory GroupActivity.fromJson(Map<String, dynamic> json) => GroupActivity(
        id: json['id'] as String,
        title: json['title'] as String,
        when: json['when'] as String,
        startAt: json['startAt'] != null ? DateTime.parse(json['startAt'] as String).toLocal() : null,
        tag: json['tag'] as String,
        coach: json['coach'] as String?,
      );
}

/// GET /activities — the full schedule (Ecran4-RDV.dc.html).
final activitiesProvider = FutureProvider<List<GroupActivity>>((ref) async {
  final res = await ApiClient().getList('/activities');
  return res.map((e) => GroupActivity.fromJson(e as Map<String, dynamic>)).toList();
});

/// POST /activities/:id/join
Future<void> joinActivity(String id) => ApiClient().post('/activities/$id/join', {});

/// The activities joined this session, shared between Accueil and
/// Activités so "Rejoindre" turns into "Voir la discussion" on both —
/// the API doesn't persist participants yet (see the TODO in
/// GroupActivitiesController.join), so this is the client-side stand-in.
class JoinedActivities extends Notifier<Set<String>> {
  @override
  Set<String> build() => {};

  void add(String id) => state = {...state, id};
}

final joinedActivitiesProvider = NotifierProvider<JoinedActivities, Set<String>>(JoinedActivities.new);
