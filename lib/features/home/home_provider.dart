import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../activities/activities_provider.dart';
import '../auth/auth_provider.dart';

class ContentStep {
  ContentStep({
    required this.title,
    required this.description,
    this.author,
    this.freeAvailable = false,
    this.freeUrl,
  });
  final String title;
  final String description;
  /// "Club lecture" steps only — the book this week proposes.
  final String? author;
  /// Whether [freeUrl] points to a legally free (public-domain) full text.
  final bool freeAvailable;
  /// Relative path served by the API (e.g. "/books/candide.pdf") — see [apiUrl].
  final String? freeUrl;

  factory ContentStep.fromJson(Map<String, dynamic> json) => ContentStep(
        title: json['title'] as String,
        description: json['description'] as String,
        author: json['author'] as String?,
        freeAvailable: json['freeAvailable'] as bool? ?? false,
        freeUrl: json['freeUrl'] as String?,
      );
}

class ContentItem {
  ContentItem({
    required this.id,
    required this.title,
    required this.format,
    required this.length,
    this.tags = const [],
    this.body,
    this.audioUrl,
    this.videoUrl,
    this.steps,
  });
  final String id;
  final String title;
  final String format;
  final String length;
  final List<String> tags;
  final String? body;
  final String? audioUrl;
  /// An external demo video (e.g. YouTube) — linked, not hosted.
  final String? videoUrl;
  final List<ContentStep>? steps;

  factory ContentItem.fromJson(Map<String, dynamic> json) => ContentItem(
        id: json['id'] as String,
        title: json['title'] as String,
        format: json['format'] as String,
        length: json['length'] as String,
        tags: (json['tags'] as List<dynamic>? ?? []).map((t) => t as String).toList(),
        body: json['body'] as String?,
        audioUrl: json['audioUrl'] as String?,
        videoUrl: json['videoUrl'] as String?,
        steps: (json['steps'] as List<dynamic>?)
            ?.map((s) => ContentStep.fromJson(s as Map<String, dynamic>))
            .toList(),
      );
}

/// GET /users/me — just the full name, for the greeting ("Bonjour, X").
/// The rest of the app only ever shows [username], never this.
final currentUserNameProvider = FutureProvider<String?>((ref) async {
  final token = ref.watch(authTokenProvider);
  if (token == null) return null;
  final res = await ApiClient(token: token).get('/users/me');
  return res['fullName'] as String?;
});

/// GET /content — ranked by the signed-in user's interests when a token
/// is available (see "Personnalisation du contenu" in the technical
/// proposal doc).
final homeContentProvider = FutureProvider<List<ContentItem>>((ref) async {
  final token = ref.watch(authTokenProvider);
  final res = await ApiClient(token: token).getList('/content');
  return res.map((e) => ContentItem.fromJson(e as Map<String, dynamic>)).toList();
});

/// GET /activities/next — feeds the "Votre prochaine activité" card.
final nextActivityProvider = FutureProvider<GroupActivity>((ref) async {
  final res = await ApiClient().get('/activities/next');
  return GroupActivity.fromJson(res);
});

/// GET /content/daily-digest/today — "Ma radio du jour". Null before
/// anyone on the team has recorded today's (see ContentService.todayDigest
/// on the API side) — the card is hidden rather than showing yesterday's.
final dailyDigestProvider = FutureProvider<ContentItem?>((ref) async {
  final res = await ApiClient().getOrNull('/content/daily-digest/today');
  return res == null ? null : ContentItem.fromJson(res);
});
