import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../auth/auth_provider.dart';

class ContentStep {
  ContentStep({required this.title, required this.description});
  final String title;
  final String description;

  factory ContentStep.fromJson(Map<String, dynamic> json) => ContentStep(
        title: json['title'] as String,
        description: json['description'] as String,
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
    this.steps,
  });
  final String id;
  final String title;
  final String format;
  final String length;
  final List<String> tags;
  final String? body;
  final String? audioUrl;
  final List<ContentStep>? steps;

  factory ContentItem.fromJson(Map<String, dynamic> json) => ContentItem(
        id: json['id'] as String,
        title: json['title'] as String,
        format: json['format'] as String,
        length: json['length'] as String,
        tags: (json['tags'] as List<dynamic>? ?? []).map((t) => t as String).toList(),
        body: json['body'] as String?,
        audioUrl: json['audioUrl'] as String?,
        steps: (json['steps'] as List<dynamic>?)
            ?.map((s) => ContentStep.fromJson(s as Map<String, dynamic>))
            .toList(),
      );
}

class NextActivity {
  NextActivity({required this.title, required this.when, this.coach});
  final String title;
  final String when;
  final String? coach;

  factory NextActivity.fromJson(Map<String, dynamic> json) => NextActivity(
        title: json['title'] as String,
        when: json['when'] as String,
        coach: json['coach'] as String?,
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
final nextActivityProvider = FutureProvider<NextActivity>((ref) async {
  final res = await ApiClient().get('/activities/next');
  return NextActivity.fromJson(res);
});
