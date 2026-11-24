import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../auth/auth_provider.dart';

class ForumPost {
  ForumPost({
    required this.id,
    required this.authorUsername,
    required this.title,
    required this.format,
    required this.tag,
    required this.status,
    required this.repliesCount,
  });

  final String id;
  final String authorUsername;
  final String title;
  final String format;
  final String tag;
  final String status; // pending | published | rejected
  final int repliesCount;

  bool get isPending => status == 'pending';

  factory ForumPost.fromJson(Map<String, dynamic> json) => ForumPost(
        id: json['id'] as String,
        authorUsername: json['authorUsername'] as String,
        title: json['title'] as String,
        format: json['format'] as String,
        tag: json['tag'] as String,
        status: json['status'] as String,
        repliesCount: json['repliesCount'] as int,
      );
}

/// GET /posts — published posts for everyone, plus the caller's own
/// pending/rejected ones (see Ecran5-Forum.dc.html's "en cours de
/// vérification" badge, and the moderation diagram in the technical
/// proposal doc).
final forumPostsProvider = FutureProvider<List<ForumPost>>((ref) async {
  final token = ref.watch(authTokenProvider);
  final res = await ApiClient(token: token).getList('/posts');
  return res.map((e) => ForumPost.fromJson(e as Map<String, dynamic>)).toList();
});

/// GET /posts?activityId= — one activity's own discussion thread, the
/// moderated alternative to a live group chat (see the owner's "comme des
/// groupes WhatsApp" idea: same review pipeline as the general Forum,
/// just scoped to a single activity instead of asynchronous and global).
final activityPostsProvider =
    FutureProvider.family<List<ForumPost>, String>((ref, activityId) async {
  final token = ref.watch(authTokenProvider);
  final res = await ApiClient(token: token).getList('/posts?activityId=$activityId');
  return res.map((e) => ForumPost.fromJson(e as Map<String, dynamic>)).toList();
});

class ForumController {
  ForumController(this.ref);
  final Ref ref;

  /// POST /posts — always lands as `pending`, never visible to others
  /// until a coach reviews it. Pass [activityId] when sharing from an
  /// activity's own thread rather than the general Forum.
  Future<void> createPost({
    required String title,
    required String tag,
    required String format,
    String? activityId,
  }) async {
    final token = ref.read(authTokenProvider);
    await ApiClient(token: token).post('/posts', {
      'title': title,
      'tag': tag,
      'format': format,
      'activityId': ?activityId,
    });
    ref.invalidate(forumPostsProvider);
    if (activityId != null) ref.invalidate(activityPostsProvider(activityId));
  }

  /// POST /posts/:id/report
  Future<void> report(String id) async {
    await ApiClient().post('/posts/$id/report', {});
  }
}

final forumControllerProvider = Provider((ref) => ForumController(ref));
